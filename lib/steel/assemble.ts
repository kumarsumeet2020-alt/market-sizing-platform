import { fetchFredCsv } from "./fred";
import { runForecast } from "./forecast";
import { fetchGdeltTone, fetchSteelNews } from "./news";
import { fetchYahooDaily, pctChange, toWeekly } from "./yahoo";
import type { DriverSeries, SeriesPoint, SteelDashboardData } from "./types";

const DRIVER_SPECS = [
  { id: "VALE", label: "Iron ore (Vale proxy)", proxyFor: "Iron ore input cost", unit: "USD", source: "Yahoo Finance (VALE)" },
  { id: "HG=F", label: "Copper futures", proxyFor: "Industrial demand", unit: "USD/lb", source: "Yahoo Finance (HG=F)" },
  { id: "CL=F", label: "Crude oil (WTI)", proxyFor: "Energy cost", unit: "USD/bbl", source: "Yahoo Finance (CL=F)" },
  { id: "DX-Y.NYB", label: "US dollar index", proxyFor: "FX headwind/tailwind", unit: "index", source: "Yahoo Finance (DXY)" },
  { id: "FXI", label: "China large-cap ETF", proxyFor: "China demand", unit: "USD", source: "Yahoo Finance (FXI)" },
  { id: "SLX", label: "Steel equities ETF", proxyFor: "Market expectations for steelmakers", unit: "USD", source: "Yahoo Finance (SLX)" },
] as const;

export async function getSteelDashboardData(): Promise<SteelDashboardData> {
  const errors: string[] = [];

  const [hrcDaily, ppiMonthly, news, tone, ...driverDailies] = await Promise.all([
    fetchYahooDaily("HRC=F", "2y"),
    fetchFredCsv("WPU101707"),
    fetchSteelNews(),
    fetchGdeltTone(),
    ...DRIVER_SPECS.map((d) => fetchYahooDaily(d.id, "2y")),
  ]);

  if (!hrcDaily) errors.push("HRC futures feed (Yahoo Finance) unavailable — price and forecast sections degraded.");
  if (!ppiMonthly) errors.push("FRED steel PPI feed unavailable.");
  if (!news) errors.push("Google News feed unavailable — headlines hidden.");
  if (!tone) errors.push("GDELT news-tone feed unavailable — tone signal hidden.");

  const hrcWeekly = hrcDaily ? toWeekly(hrcDaily) : null;

  const drivers: DriverSeries[] = [];
  DRIVER_SPECS.forEach((spec, i) => {
    const daily = driverDailies[i];
    if (!daily) {
      errors.push(`Driver feed ${spec.label} unavailable.`);
      return;
    }
    const weekly = toWeekly(daily);
    drivers.push({
      ...spec,
      points: weekly,
      last: weekly[weekly.length - 1].value,
      change4w: roundOrNull(pctChange(weekly, 4)),
    });
  });

  const forecast =
    hrcWeekly && hrcWeekly.length >= 60
      ? runForecast(hrcWeekly, drivers.map((d) => ({ label: d.label, points: d.points })))
      : null;
  if (hrcWeekly && !forecast) errors.push("Forecast model could not be fit (insufficient aligned history).");

  return {
    asOf: new Date().toISOString(),
    hrc: hrcWeekly ? summarizeHrc(hrcWeekly) : null,
    ppi: ppiMonthly ? summarizePpi(ppiMonthly) : null,
    drivers,
    forecast,
    news: news ?? [],
    tone,
    errors,
  };
}

function summarizeHrc(weekly: SeriesPoint[]): NonNullable<SteelDashboardData["hrc"]> {
  const last52 = weekly.slice(-52);
  return {
    points: weekly,
    last: weekly[weekly.length - 1].value,
    lastDate: weekly[weekly.length - 1].date,
    change4wPct: roundOrNull(pctChange(weekly, 4)),
    change52wPct: roundOrNull(pctChange(weekly, 52)),
    high52w: Math.max(...last52.map((p) => p.value)),
    low52w: Math.min(...last52.map((p) => p.value)),
  };
}

function summarizePpi(monthly: SeriesPoint[]): NonNullable<SteelDashboardData["ppi"]> {
  const points = monthly.slice(-120); // last 10 years is plenty for the chart
  return {
    points,
    last: points[points.length - 1].value,
    lastDate: points[points.length - 1].date,
    changeYoYPct: roundOrNull(pctChange(points, 12)),
  };
}

function roundOrNull(x: number | null): number | null {
  return x == null ? null : Math.round(x * 10) / 10;
}
