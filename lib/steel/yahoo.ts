import { fetchWithRetry } from "./http";
import type { SeriesPoint } from "./types";

const REVALIDATE_SECONDS = 1800;

type YahooChartResponse = {
  chart?: {
    result?: Array<{
      timestamp?: number[];
      indicators?: { quote?: Array<{ close?: Array<number | null> }> };
    }>;
    error?: { description?: string } | null;
  };
};

/** Fetch daily closes for a Yahoo Finance symbol. Returns null on any failure. */
export async function fetchYahooDaily(
  symbol: string,
  range: "1y" | "2y" | "5y" = "2y"
): Promise<SeriesPoint[] | null> {
  const url = `https://query1.finance.yahoo.com/v8/finance/chart/${encodeURIComponent(
    symbol
  )}?range=${range}&interval=1d`;
  try {
    const res = await fetchWithRetry(url, {
      headers: { "User-Agent": "Mozilla/5.0 (steel-dashboard)" },
      next: { revalidate: REVALIDATE_SECONDS },
    });
    if (!res) return null;
    const json = (await res.json()) as YahooChartResponse;
    const result = json.chart?.result?.[0];
    const timestamps = result?.timestamp;
    const closes = result?.indicators?.quote?.[0]?.close;
    if (!timestamps || !closes) return null;
    const points: SeriesPoint[] = [];
    for (let i = 0; i < timestamps.length; i++) {
      const close = closes[i];
      if (close == null || !Number.isFinite(close)) continue;
      points.push({ date: toIsoDate(timestamps[i] * 1000), value: close });
    }
    return points.length > 0 ? points : null;
  } catch {
    return null;
  }
}

/** Resample daily points to weekly (last observation of each ISO week). */
export function toWeekly(points: SeriesPoint[]): SeriesPoint[] {
  const byWeek = new Map<string, SeriesPoint>();
  for (const p of points) {
    byWeek.set(isoWeekKey(p.date), p); // points are chronological; last wins
  }
  return [...byWeek.values()].sort((a, b) => a.date.localeCompare(b.date));
}

export function pctChange(points: SeriesPoint[], lookback: number): number | null {
  if (points.length <= lookback) return null;
  const last = points[points.length - 1].value;
  const prev = points[points.length - 1 - lookback].value;
  if (prev === 0) return null;
  return ((last - prev) / prev) * 100;
}

function toIsoDate(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}

function isoWeekKey(isoDate: string): string {
  const d = new Date(isoDate + "T00:00:00Z");
  // Shift to Thursday of the same ISO week to derive week-year safely
  const day = d.getUTCDay() || 7;
  d.setUTCDate(d.getUTCDate() + 4 - day);
  const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
  const week = Math.ceil(((d.getTime() - yearStart.getTime()) / 86400000 + 1) / 7);
  return `${d.getUTCFullYear()}-W${String(week).padStart(2, "0")}`;
}
