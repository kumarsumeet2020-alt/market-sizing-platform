// Shared types for the steel price dashboard.

export type SeriesPoint = { date: string; value: number }; // date = ISO yyyy-mm-dd

export type DriverSeries = {
  id: string;
  label: string;
  /** What this series proxies for, shown in the UI (e.g. "Iron ore (via Vale)") */
  proxyFor: string;
  unit: string;
  source: string;
  points: SeriesPoint[];
  last: number;
  change4w: number | null; // 4-week % change
};

export type ForecastPoint = {
  date: string;
  horizonWeeks: number;
  central: number;
  low80: number;
  high80: number;
  bull: number;
  bear: number;
};

export type DriverContribution = {
  label: string;
  /** Contribution to the 13-week log-return forecast, in percentage points of price */
  contributionPct: number;
};

export type Backtest = {
  horizonWeeks: number;
  nOrigins: number;
  modelMapePct: number;
  naiveMapePct: number;
};

export type NewsItem = {
  title: string;
  link: string;
  sourceName: string;
  pubDate: string;
  sentiment: number; // -1..1, price-direction sentiment (positive = bullish for prices)
  themes: string[];
};

export type ToneSummary = {
  avg7d: number;
  avg90d: number;
  std90d: number;
  signal: "bullish" | "bearish" | "neutral";
  timeline: SeriesPoint[]; // daily average tone
};

export type SteelDashboardData = {
  asOf: string; // ISO timestamp of assembly
  hrc: {
    points: SeriesPoint[]; // weekly closes
    last: number;
    lastDate: string;
    change4wPct: number | null;
    change52wPct: number | null;
    high52w: number;
    low52w: number;
  } | null;
  ppi: { points: SeriesPoint[]; last: number; lastDate: string; changeYoYPct: number | null } | null;
  drivers: DriverSeries[];
  forecast: {
    points: ForecastPoint[];
    contributions: DriverContribution[];
    backtests: Backtest[];
    residualStdPctByHorizon: Record<number, number>;
  } | null;
  news: NewsItem[];
  tone: ToneSummary | null;
  errors: string[]; // non-fatal source failures, surfaced in the UI
};
