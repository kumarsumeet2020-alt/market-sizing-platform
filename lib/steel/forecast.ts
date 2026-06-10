import type { Backtest, DriverContribution, ForecastPoint, SeriesPoint } from "./types";

/**
 * Driver-based price forecast for weekly HRC futures.
 *
 * Method (deliberately simple and auditable, per the consultant skill's
 * analytics standards):
 *  - Direct multi-horizon ridge regression: for each horizon h, regress the
 *    h-week-ahead log return of HRC on today's observable features.
 *  - Features: HRC momentum (4w, 12w), deviation from 26w mean (mean
 *    reversion), and 4-week log returns of each driver series.
 *  - 80% intervals from in-sample residual std per horizon.
 *  - Backtest: rolling-origin, model vs naive (random walk) MAPE — reported
 *    honestly in the UI even when naive wins.
 *  - Scenarios: bull/bear apply +/-1 std shocks to each driver feature and
 *    reprice through the fitted coefficients (driver-consistent, not just
 *    wider bands).
 */

export const HORIZONS_WEEKS = [4, 8, 13, 26] as const;
const RIDGE_LAMBDA = 2.0; // on standardized features; mild shrinkage for ~90 samples x ~9 features

type FeatureMatrix = {
  rows: number[][]; // [t][feature]
  targetDates: string[]; // date of feature row t
  featureLabels: string[];
};

export type ForecastResult = {
  points: ForecastPoint[];
  contributions: DriverContribution[];
  backtests: Backtest[];
  residualStdPctByHorizon: Record<number, number>;
};

export function runForecast(
  hrcWeekly: SeriesPoint[],
  drivers: Array<{ label: string; points: SeriesPoint[] }>
): ForecastResult | null {
  if (hrcWeekly.length < 60) return null;

  const aligned = alignWeekly(hrcWeekly, drivers);
  if (!aligned) return null;
  const { dates, hrc, driverValues, driverLabels } = aligned;

  const features = buildFeatures(dates, hrc, driverValues, driverLabels);
  if (!features) return null;

  const lastIdx = features.rows.length - 1;
  const lastPrice = hrc[hrc.length - 1];
  const lastDate = dates[dates.length - 1];

  const points: ForecastPoint[] = [];
  const residualStdPctByHorizon: Record<number, number> = {};
  let contributions: DriverContribution[] = [];

  for (const h of HORIZONS_WEEKS) {
    const fit = fitHorizon(features, hrc, h);
    if (!fit) return null;
    const { beta, residStd, means, stds } = fit;

    const xRaw = features.rows[lastIdx];
    const x = standardize(xRaw, means, stds);
    const predLogRet = dot(beta.slice(1), x) + beta[0];
    const central = lastPrice * Math.exp(predLogRet);
    const z80 = 1.2816;
    const low80 = lastPrice * Math.exp(predLogRet - z80 * residStd);
    const high80 = lastPrice * Math.exp(predLogRet + z80 * residStd);

    // Scenario: shock each driver feature by +/-1 std in the direction of its
    // coefficient (bull = all drivers move price-supportive, bear = opposite).
    // Momentum/mean-reversion features (first 3) are state, not scenario levers.
    let scenarioShift = 0;
    for (let j = 3; j < x.length; j++) scenarioShift += Math.abs(beta[1 + j]);
    const bull = lastPrice * Math.exp(predLogRet + scenarioShift);
    const bear = lastPrice * Math.exp(predLogRet - scenarioShift);

    residualStdPctByHorizon[h] = residStd * 100;
    points.push({
      date: addWeeks(lastDate, h),
      horizonWeeks: h,
      central: round1(central),
      low80: round1(low80),
      high80: round1(high80),
      bull: round1(bull),
      bear: round1(bear),
    });

    // Driver contribution decomposition at the 13-week horizon
    if (h === 13) {
      contributions = features.featureLabels.map((label, j) => ({
        label,
        contributionPct: round2((beta[1 + j] * x[j]) * 100),
      }));
      contributions.sort((a, b) => Math.abs(b.contributionPct) - Math.abs(a.contributionPct));
    }
  }

  const backtests = backtest(features, hrc, 4, 30);

  return { points, contributions, backtests: backtests ? [backtests] : [], residualStdPctByHorizon };
}

// ---------- feature engineering ----------

function alignWeekly(
  hrcWeekly: SeriesPoint[],
  drivers: Array<{ label: string; points: SeriesPoint[] }>
): { dates: string[]; hrc: number[]; driverValues: number[][]; driverLabels: string[] } | null {
  const usable = drivers.filter((d) => d.points.length >= 60);
  if (usable.length < 3) return null; // need a critical mass of drivers

  // Align by sample index from the end: weekly series from the same fetch
  // window line up closely enough, and exact-date joins would drop weeks
  // where exchanges differ on holidays.
  const n = Math.min(hrcWeekly.length, ...usable.map((d) => d.points.length));
  const dates = hrcWeekly.slice(-n).map((p) => p.date);
  const hrc = hrcWeekly.slice(-n).map((p) => p.value);
  const driverValues = usable.map((d) => d.points.slice(-n).map((p) => p.value));
  return { dates, hrc, driverValues, driverLabels: usable.map((d) => d.label) };
}

function buildFeatures(
  dates: string[],
  hrc: number[],
  driverValues: number[][],
  driverLabels: string[]
): FeatureMatrix | null {
  const start = 26; // need 26w of history for the longest lookback
  if (hrc.length - start < 40) return null;
  const rows: number[][] = [];
  const targetDates: string[] = [];
  for (let t = start; t < hrc.length; t++) {
    const ma26 = mean(hrc.slice(t - 26, t));
    const row = [
      Math.log(hrc[t] / hrc[t - 4]), // 4w momentum
      Math.log(hrc[t] / hrc[t - 12]), // 12w momentum
      Math.log(hrc[t] / ma26), // deviation from 26w mean
      ...driverValues.map((v) => Math.log(v[t] / v[t - 4])), // driver 4w returns
    ];
    if (row.some((x) => !Number.isFinite(x))) return null;
    rows.push(row);
    targetDates.push(dates[t]);
  }
  return {
    rows,
    targetDates,
    featureLabels: ["HRC 4w momentum", "HRC 12w momentum", "Deviation from 26w avg", ...driverLabels],
  };
}

// ---------- ridge regression ----------

function fitHorizon(
  features: FeatureMatrix,
  hrc: number[],
  h: number
): { beta: number[]; residStd: number; means: number[]; stds: number[] } | null {
  const offset = hrc.length - features.rows.length; // hrc index of feature row 0
  const X: number[][] = [];
  const y: number[] = [];
  for (let t = 0; t < features.rows.length - h; t++) {
    X.push(features.rows[t]);
    y.push(Math.log(hrc[offset + t + h] / hrc[offset + t]));
  }
  if (X.length < 30) return null;
  return ridge(X, y);
}

function ridge(
  X: number[][],
  y: number[]
): { beta: number[]; residStd: number; means: number[]; stds: number[] } | null {
  const p = X[0].length;
  const means = Array.from({ length: p }, (_, j) => mean(X.map((r) => r[j])));
  const stds = Array.from({ length: p }, (_, j) => {
    const s = Math.sqrt(mean(X.map((r) => (r[j] - means[j]) ** 2)));
    return s > 1e-9 ? s : 1;
  });
  const Xs = X.map((r) => standardize(r, means, stds));
  const yMean = mean(y);
  const yc = y.map((v) => v - yMean);

  // Solve (Xs'Xs + lambda I) b = Xs'yc
  const A: number[][] = Array.from({ length: p }, (_, i) =>
    Array.from({ length: p }, (_, j) => {
      let s = 0;
      for (let t = 0; t < Xs.length; t++) s += Xs[t][i] * Xs[t][j];
      return s + (i === j ? RIDGE_LAMBDA : 0);
    })
  );
  const b: number[] = Array.from({ length: p }, (_, i) => {
    let s = 0;
    for (let t = 0; t < Xs.length; t++) s += Xs[t][i] * yc[t];
    return s;
  });
  const coef = solve(A, b);
  if (!coef) return null;

  let sse = 0;
  for (let t = 0; t < Xs.length; t++) {
    const pred = yMean + dot(coef, Xs[t]);
    sse += (y[t] - pred) ** 2;
  }
  const residStd = Math.sqrt(sse / Math.max(1, Xs.length - p - 1));
  return { beta: [yMean, ...coef], residStd, means, stds };
}

/** Gaussian elimination with partial pivoting. */
function solve(A: number[][], b: number[]): number[] | null {
  const n = A.length;
  const M = A.map((row, i) => [...row, b[i]]);
  for (let col = 0; col < n; col++) {
    let pivot = col;
    for (let r = col + 1; r < n; r++) if (Math.abs(M[r][col]) > Math.abs(M[pivot][col])) pivot = r;
    if (Math.abs(M[pivot][col]) < 1e-12) return null;
    [M[col], M[pivot]] = [M[pivot], M[col]];
    for (let r = 0; r < n; r++) {
      if (r === col) continue;
      const f = M[r][col] / M[col][col];
      for (let c = col; c <= n; c++) M[r][c] -= f * M[col][c];
    }
  }
  return M.map((row, i) => row[n] / row[i]);
}

// ---------- backtest ----------

function backtest(features: FeatureMatrix, hrc: number[], h: number, nOrigins: number): Backtest | null {
  const offset = hrc.length - features.rows.length;
  const lastOrigin = features.rows.length - 1 - h;
  const firstOrigin = Math.max(40, lastOrigin - nOrigins + 1);
  if (lastOrigin <= firstOrigin) return null;

  let modelApe = 0;
  let naiveApe = 0;
  let n = 0;
  for (let origin = firstOrigin; origin <= lastOrigin; origin++) {
    // Train only on data available at the origin
    const X = features.rows.slice(0, origin - h);
    const y: number[] = [];
    for (let t = 0; t < origin - h; t++) y.push(Math.log(hrc[offset + t + h] / hrc[offset + t]));
    if (X.length < 30) continue;
    const fit = ridge(X, y);
    if (!fit) continue;
    const x = standardize(features.rows[origin], fit.means, fit.stds);
    const priceNow = hrc[offset + origin];
    const actual = hrc[offset + origin + h];
    const predicted = priceNow * Math.exp(fit.beta[0] + dot(fit.beta.slice(1), x));
    modelApe += Math.abs(predicted - actual) / actual;
    naiveApe += Math.abs(priceNow - actual) / actual; // random walk
    n++;
  }
  if (n < 10) return null;
  return {
    horizonWeeks: h,
    nOrigins: n,
    modelMapePct: round2((modelApe / n) * 100),
    naiveMapePct: round2((naiveApe / n) * 100),
  };
}

// ---------- small utils ----------

function standardize(row: number[], means: number[], stds: number[]): number[] {
  return row.map((v, j) => (v - means[j]) / stds[j]);
}

function dot(a: number[], b: number[]): number {
  let s = 0;
  for (let i = 0; i < a.length; i++) s += a[i] * b[i];
  return s;
}

function mean(xs: number[]): number {
  return xs.reduce((a, b) => a + b, 0) / Math.max(1, xs.length);
}

function addWeeks(isoDate: string, weeks: number): string {
  const d = new Date(isoDate + "T00:00:00Z");
  d.setUTCDate(d.getUTCDate() + weeks * 7);
  return d.toISOString().slice(0, 10);
}

function round1(x: number): number {
  return Math.round(x * 10) / 10;
}

function round2(x: number): number {
  return Math.round(x * 100) / 100;
}
