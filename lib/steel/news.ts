import { fetchWithRetry } from "./http";
import type { NewsItem, SeriesPoint, ToneSummary } from "./types";

const REVALIDATE_SECONDS = 1800;

/**
 * Price-direction lexicon: positive = bullish for steel PRICES (not "good news").
 * E.g. "shortage" and "tariff" push prices up; "glut" pushes them down.
 */
const BULLISH = [
  "rise", "rises", "rising", "surge", "surges", "soar", "soars", "rally", "rallies",
  "rebound", "rebounds", "jump", "jumps", "climb", "climbs", "gain", "gains", "hike", "hikes",
  "increase", "increases", "shortage", "tight supply", "strong demand", "robust demand",
  "tariff", "tariffs", "duty", "duties", "curb", "curbs", "cuts output", "output cut",
  "production cut", "capacity cut", "stimulus", "record high", "all-time high", "upturn",
];
const BEARISH = [
  "fall", "falls", "falling", "drop", "drops", "slump", "slumps", "plunge", "plunges",
  "decline", "declines", "slide", "slides", "tumble", "tumbles", "sink", "sinks",
  "weak demand", "soft demand", "sluggish", "glut", "oversupply", "overcapacity",
  "surplus", "dumping", "cheap imports", "downturn", "recession", "slowdown",
  "record low", "cuts price", "price cut", "discount", "destock", "destocking",
];

const THEMES: Array<{ tag: string; words: string[] }> = [
  { tag: "Tariffs & trade", words: ["tariff", "duty", "duties", "trade", "import", "export", "dumping", "anti-dumping", "quota", "cbam"] },
  { tag: "China", words: ["china", "chinese", "beijing"] },
  { tag: "Demand & construction", words: ["demand", "construction", "infrastructure", "auto", "automotive", "housing", "manufacturing"] },
  { tag: "Supply & capacity", words: ["supply", "capacity", "production", "output", "mill", "furnace", "inventory", "stocks"] },
  { tag: "Costs & energy", words: ["iron ore", "coal", "coking", "scrap", "energy", "electricity", "gas", "cost"] },
  { tag: "Green steel", words: ["green steel", "decarbon", "hydrogen", "emission", "carbon"] },
];

export async function fetchSteelNews(): Promise<NewsItem[] | null> {
  const url =
    "https://news.google.com/rss/search?q=%22steel%20prices%22&hl=en-US&gl=US&ceid=US:en";
  try {
    const res = await fetchWithRetry(url, {
      headers: { "User-Agent": "Mozilla/5.0 (steel-dashboard)" },
      next: { revalidate: REVALIDATE_SECONDS },
    });
    if (!res) return null;
    const xml = await res.text();
    const items: NewsItem[] = [];
    for (const block of xml.split("<item>").slice(1, 26)) {
      const title = decodeEntities(extract(block, "title") ?? "");
      const link = extract(block, "link") ?? "";
      const pubDate = extract(block, "pubDate") ?? "";
      const sourceName = decodeEntities(extractTagContent(block, "source") ?? "");
      if (!title) continue;
      items.push({
        title,
        link,
        sourceName,
        pubDate,
        sentiment: scoreSentiment(title),
        themes: tagThemes(title),
      });
    }
    return items.length > 0 ? items : null;
  } catch {
    return null;
  }
}

/**
 * GDELT global news tone for steel-price coverage (daily average tone, ~6 months).
 * Tone is GDELT's own document-level sentiment (-10..+10 in practice).
 * Rate-limited to 1 req / 5s — fine behind our 30-minute cache.
 */
export async function fetchGdeltTone(): Promise<ToneSummary | null> {
  const url =
    "https://api.gdeltproject.org/api/v2/doc/doc?query=%22steel%20prices%22&mode=timelinetone&timespan=6months&format=json";
  try {
    const res = await fetchWithRetry(url, {
      headers: { "User-Agent": "Mozilla/5.0 (steel-dashboard)" },
      next: { revalidate: REVALIDATE_SECONDS },
    });
    if (!res) return null;
    const json = (await res.json()) as {
      timeline?: Array<{ data?: Array<{ date: string; value: number }> }>;
    };
    const raw = json.timeline?.[0]?.data;
    if (!raw || raw.length < 30) return null;
    const timeline: SeriesPoint[] = raw.map((d) => ({
      // GDELT dates look like 20260601T000000Z
      date: `${d.date.slice(0, 4)}-${d.date.slice(4, 6)}-${d.date.slice(6, 8)}`,
      value: d.value,
    }));
    const values90d = timeline.slice(-90).map((p) => p.value);
    const values7d = timeline.slice(-7).map((p) => p.value);
    const avg90d = mean(values90d);
    const std90d = std(values90d, avg90d);
    const avg7d = mean(values7d);
    const signal =
      avg7d > avg90d + 0.5 * std90d ? "bullish" : avg7d < avg90d - 0.5 * std90d ? "bearish" : "neutral";
    return { avg7d, avg90d, std90d, signal, timeline };
  } catch {
    return null;
  }
}

export function scoreSentiment(text: string): number {
  const t = text.toLowerCase();
  let score = 0;
  for (const w of BULLISH) if (t.includes(w)) score += 1;
  for (const w of BEARISH) if (t.includes(w)) score -= 1;
  return Math.max(-1, Math.min(1, score / 2));
}

function tagThemes(text: string): string[] {
  const t = text.toLowerCase();
  return THEMES.filter(({ words }) => words.some((w) => t.includes(w))).map(({ tag }) => tag);
}

function extract(block: string, tag: string): string | null {
  const m = block.match(new RegExp(`<${tag}[^>]*>([\\s\\S]*?)</${tag}>`));
  return m ? m[1].replace(/<!\[CDATA\[([\s\S]*?)\]\]>/, "$1").trim() : null;
}

// <source url="...">Name</source>
function extractTagContent(block: string, tag: string): string | null {
  return extract(block, tag);
}

function decodeEntities(s: string): string {
  return s
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;|&apos;/g, "'");
}

function mean(xs: number[]): number {
  return xs.reduce((a, b) => a + b, 0) / Math.max(1, xs.length);
}

function std(xs: number[], mu: number): number {
  if (xs.length < 2) return 0;
  return Math.sqrt(xs.reduce((a, b) => a + (b - mu) ** 2, 0) / (xs.length - 1));
}
