import { fetchWithRetry } from "./http";
import type { SeriesPoint } from "./types";

const REVALIDATE_SECONDS = 6 * 3600; // monthly series; refresh a few times a day

/**
 * Fetch a FRED series via the keyless fredgraph CSV endpoint.
 * Example series: WPU101707 = PPI, Steel Mill Products (monthly, official BLS data).
 */
export async function fetchFredCsv(seriesId: string): Promise<SeriesPoint[] | null> {
  const url = `https://fred.stlouisfed.org/graph/fredgraph.csv?id=${encodeURIComponent(seriesId)}`;
  try {
    const res = await fetchWithRetry(url, { next: { revalidate: REVALIDATE_SECONDS } });
    if (!res) return null;
    const text = await res.text();
    const lines = text.trim().split("\n").slice(1); // drop header
    const points: SeriesPoint[] = [];
    for (const line of lines) {
      const [date, raw] = line.split(",");
      const value = Number(raw);
      if (!date || !Number.isFinite(value)) continue; // FRED uses "." for missing
      points.push({ date, value });
    }
    return points.length > 0 ? points : null;
  } catch {
    return null;
  }
}
