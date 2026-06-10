"use client";

import * as React from "react";
import Link from "next/link";
import {
  Area,
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ComposedChart,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import type { SteelDashboardData } from "@/lib/steel/types";

const NAVY = "#1f335c";
const ACCENT = "#e87122";
const GRAY = "#94a3b8";
const GREEN = "#15803d";
const RED = "#b91c1c";

export function SteelDashboard({ data }: { data: SteelDashboardData }) {
  const { hrc, forecast, tone } = data;
  const f13 = forecast?.points.find((p) => p.horizonWeeks === 13);
  const bt = forecast?.backtests[0];

  return (
    <main className="p-4 md:p-6 lg:p-8">
      <div className="mx-auto max-w-7xl space-y-6">
        <Header data={data} />

        {data.errors.length > 0 && (
          <div className="rounded-3xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-800">
            <p className="font-semibold">Degraded data feeds</p>
            <ul className="mt-1 list-disc pl-5">
              {data.errors.map((e) => (
                <li key={e}>{e}</li>
              ))}
            </ul>
          </div>
        )}

        {/* KPI headline row — the answer first */}
        <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
          <Kpi
            title="US HRC futures (front month)"
            value={hrc ? `$${fmt(hrc.last)}/t` : "n/a"}
            sub={
              hrc
                ? `${signed(hrc.change4wPct)}% vs 4 wks ago · 52w range $${fmt(hrc.low52w)}–$${fmt(hrc.high52w)}`
                : "feed unavailable"
            }
            tone={toneOf(hrc?.change4wPct)}
          />
          <Kpi
            title="Model view, 13 weeks out"
            value={f13 && hrc ? `$${fmt(f13.central)}/t (${signed(((f13.central - hrc.last) / hrc.last) * 100)}%)` : "n/a"}
            sub={f13 ? `80% band $${fmt(f13.low80)}–$${fmt(f13.high80)}` : "model not fit"}
            tone={f13 && hrc ? toneOf(f13.central - hrc.last) : "neutral"}
          />
          <Kpi
            title="News tone (GDELT, 7d vs 90d)"
            value={tone ? tone.signal.toUpperCase() : "n/a"}
            sub={
              tone
                ? `7d avg ${tone.avg7d.toFixed(2)} vs 90d avg ${tone.avg90d.toFixed(2)}`
                : "feed unavailable"
            }
            tone={tone ? (tone.signal === "bullish" ? "up" : tone.signal === "bearish" ? "down" : "neutral") : "neutral"}
          />
          <Kpi
            title="Model accuracy (backtest, 4w ahead)"
            value={bt ? `${bt.modelMapePct}% MAPE` : "n/a"}
            sub={
              bt
                ? `vs naive ${bt.naiveMapePct}% over ${bt.nOrigins} weekly origins ${
                    bt.modelMapePct <= bt.naiveMapePct ? "— model adds signal" : "— naive still competitive"
                  }`
                : "insufficient history"
            }
            tone={bt && bt.modelMapePct <= bt.naiveMapePct ? "up" : "neutral"}
          />
        </section>

        <Headline data={data} />

        <section className="grid gap-6 xl:grid-cols-[1.4fr,1fr]">
          <PriceAndForecastChart data={data} />
          <DriverPanel data={data} />
        </section>

        <section className="grid gap-6 xl:grid-cols-[1fr,1.4fr]">
          <ContributionChart data={data} />
          <NewsPanel data={data} />
        </section>

        <Methodology data={data} />
      </div>
    </main>
  );
}

function Header({ data }: { data: SteelDashboardData }) {
  return (
    <div className="flex flex-col gap-3 rounded-3xl border bg-white p-5 shadow-sm md:flex-row md:items-center md:justify-between">
      <div>
        <p className="text-xs font-semibold uppercase tracking-[0.22em] text-slate-500">Steel Price Lab</p>
        <h1 className="mt-1 text-2xl font-semibold tracking-tight">
          US hot-rolled coil — live price, drivers, and 6-month outlook
        </h1>
        <p className="mt-1 text-sm text-slate-500">
          Quantitative feeds (futures, official PPI, macro drivers) + qualitative news flow, refreshed every 30 minutes.
        </p>
      </div>
      <div className="flex flex-wrap items-center gap-2">
        <Badge label={`Data as of ${new Date(data.asOf).toUTCString().slice(5, 22)} UTC`} />
        <Badge label="Live feeds" />
        <Link href="/" className="rounded-full border bg-white px-3 py-1 text-xs font-medium text-slate-700 shadow-sm hover:bg-slate-50">
          ← Market sizing
        </Link>
      </div>
    </div>
  );
}

function Headline({ data }: { data: SteelDashboardData }) {
  const { hrc, forecast, tone } = data;
  const f13 = forecast?.points.find((p) => p.horizonWeeks === 13);
  if (!hrc || !f13) return null;
  const pct = ((f13.central - hrc.last) / hrc.last) * 100;
  const dir = pct > 2 ? "firming" : pct < -2 ? "softening" : "moving sideways";
  const toneTxt =
    tone == null
      ? ""
      : tone.signal === "neutral"
      ? " News tone is in line with its 90-day average — no qualitative red flags."
      : ` News tone is ${tone.signal} vs its 90-day average — qualitative flow ${
          (tone.signal === "bullish") === pct >= 0 ? "supports" : "cuts against"
        } the model view.`;
  return (
    <div className="rounded-3xl border-l-4 bg-white p-5 shadow-sm" style={{ borderLeftColor: ACCENT }}>
      <p className="text-sm font-semibold uppercase tracking-wide text-slate-500">So what</p>
      <p className="mt-1 text-lg font-medium text-slate-800">
        The model sees HRC {dir}: ${fmt(f13.central)}/t in 13 weeks ({signed(pct)}% vs today&apos;s ${fmt(hrc.last)}
        /t), with an 80% band of ${fmt(f13.low80)}–${fmt(f13.high80)}.{toneTxt}
      </p>
    </div>
  );
}

function PriceAndForecastChart({ data }: { data: SteelDashboardData }) {
  const { hrc, forecast } = data;
  if (!hrc) return <Card title="Price & forecast" subtitle="HRC feed unavailable" />;

  const history = hrc.points.slice(-78).map((p) => ({ date: p.date, actual: p.value }));
  const lastActual = history[history.length - 1];
  const fc = (forecast?.points ?? []).map((p) => ({
    date: p.date,
    central: p.central,
    band: [p.low80, p.high80] as [number, number],
    bull: p.bull,
    bear: p.bear,
  }));
  // Anchor forecast lines to the last actual so they connect visually
  const chartData = [
    ...history,
    ...(fc.length > 0
      ? [{ date: lastActual.date, actual: lastActual.actual, central: lastActual.actual, band: [lastActual.actual, lastActual.actual], bull: lastActual.actual, bear: lastActual.actual }, ...fc]
      : []),
  ];

  return (
    <Card
      title="HRC price history and driver-based forecast"
      subtitle="Weekly closes (18 months) with central forecast, 80% band, and bull/bear driver scenarios"
      source="Yahoo Finance HRC=F (CME US Midwest HRC index futures); model: ridge regression on price momentum + 6 macro drivers"
    >
      <div className="h-[340px] w-full">
        <ResponsiveContainer width="100%" height="100%">
          <ComposedChart data={chartData}>
            <CartesianGrid vertical={false} strokeDasharray="3 3" />
            <XAxis dataKey="date" tickLine={false} axisLine={false} minTickGap={48} tick={{ fontSize: 11 }} />
            <YAxis
              tickLine={false}
              axisLine={false}
              domain={["auto", "auto"]}
              tick={{ fontSize: 11 }}
              tickFormatter={(v: number) => `$${fmt(v)}`}
            />
            <Tooltip formatter={tooltipFmt} />
            <Area dataKey="band" stroke="none" fill={ACCENT} fillOpacity={0.15} name="80% band" />
            <Line dataKey="actual" stroke={NAVY} strokeWidth={2} dot={false} name="Actual" />
            <Line dataKey="central" stroke={ACCENT} strokeWidth={2} strokeDasharray="6 3" dot={{ r: 3 }} name="Central forecast" />
            <Line dataKey="bull" stroke={GREEN} strokeWidth={1} strokeDasharray="2 4" dot={false} name="Bull scenario" />
            <Line dataKey="bear" stroke={RED} strokeWidth={1} strokeDasharray="2 4" dot={false} name="Bear scenario" />
          </ComposedChart>
        </ResponsiveContainer>
      </div>
      {data.ppi && (
        <p className="mt-3 text-xs text-slate-500">
          Official cross-check: BLS PPI for steel mill products is {fmt(data.ppi.last)} ({data.ppi.lastDate}),{" "}
          {signed(data.ppi.changeYoYPct)}% YoY (FRED WPU101707, monthly — lags the futures market).
        </p>
      )}
    </Card>
  );
}

function DriverPanel({ data }: { data: SteelDashboardData }) {
  return (
    <Card
      title="What's moving underneath: macro drivers (4-week change)"
      subtitle="Each series proxies a fundamental steel-price driver"
      source="Yahoo Finance, weekly closes"
    >
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        {data.drivers.map((d) => (
          <div key={d.id} className="rounded-2xl bg-slate-50 p-3">
            <div className="flex items-center justify-between gap-2">
              <div>
                <p className="text-sm font-medium text-slate-800">{d.label}</p>
                <p className="text-xs text-slate-500">{d.proxyFor}</p>
              </div>
              <span
                className="rounded-full px-2 py-0.5 text-xs font-semibold"
                style={{
                  color: d.change4w == null ? GRAY : d.change4w >= 0 ? GREEN : RED,
                  backgroundColor: d.change4w == null ? "#f1f5f9" : d.change4w >= 0 ? "#f0fdf4" : "#fef2f2",
                }}
              >
                {signed(d.change4w)}%
              </span>
            </div>
            <div className="mt-2 h-[44px]">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={d.points.slice(-26)}>
                  <Line dataKey="value" stroke={NAVY} strokeWidth={1.5} dot={false} />
                  <YAxis hide domain={["auto", "auto"]} />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        ))}
      </div>
    </Card>
  );
}

function ContributionChart({ data }: { data: SteelDashboardData }) {
  const contributions = data.forecast?.contributions ?? [];
  if (contributions.length === 0)
    return <Card title="Forecast drivers" subtitle="Model not available" />;
  return (
    <Card
      title="What's pushing the 13-week forecast"
      subtitle="Contribution of each model feature to the forecast return, percentage points"
      source="Fitted ridge coefficients × current feature values"
    >
      <div className="h-[300px] w-full">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={contributions} layout="vertical" margin={{ left: 40 }}>
            <CartesianGrid horizontal={false} strokeDasharray="3 3" />
            <XAxis type="number" tickLine={false} axisLine={false} tick={{ fontSize: 11 }} tickFormatter={(v: number) => `${v}pp`} />
            <YAxis type="category" dataKey="label" width={150} tickLine={false} axisLine={false} tick={{ fontSize: 11 }} />
            <Tooltip formatter={(v) => [`${v} pp`, "Contribution"]} />
            <Bar dataKey="contributionPct" radius={[0, 6, 6, 0]}>
              {contributions.map((c) => (
                <Cell key={c.label} fill={c.contributionPct >= 0 ? GREEN : RED} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
    </Card>
  );
}

function NewsPanel({ data }: { data: SteelDashboardData }) {
  const { news, tone } = data;
  return (
    <Card
      title="Qualitative read: steel-price news flow"
      subtitle="Latest headlines scored for price direction, with GDELT global news tone"
      source={`Google News RSS ("steel prices") + GDELT DOC 2.0 tone timeline`}
    >
      {tone && (
        <div className="mb-4 h-[110px] w-full">
          <ResponsiveContainer width="100%" height="100%">
            <LineChart data={tone.timeline.slice(-120)}>
              <XAxis dataKey="date" tickLine={false} axisLine={false} minTickGap={60} tick={{ fontSize: 10 }} />
              <YAxis tickLine={false} axisLine={false} tick={{ fontSize: 10 }} width={28} />
              <Tooltip formatter={(v) => [Number(v).toFixed(2), "Avg tone"]} />
              <Line dataKey="value" stroke={NAVY} strokeWidth={1.5} dot={false} name="Avg tone" />
            </LineChart>
          </ResponsiveContainer>
        </div>
      )}
      <ul className="max-h-[300px] space-y-2 overflow-y-auto pr-1">
        {news.slice(0, 12).map((n) => (
          <li key={n.link} className="rounded-2xl border px-3 py-2">
            <a href={n.link} target="_blank" rel="noreferrer" className="text-sm font-medium text-slate-800 hover:underline">
              {n.title}
            </a>
            <div className="mt-1 flex flex-wrap items-center gap-1.5 text-xs text-slate-500">
              <span>{n.sourceName}</span>
              <SentimentBadge value={n.sentiment} />
              {n.themes.map((t) => (
                <span key={t} className="rounded-full bg-slate-100 px-2 py-0.5">{t}</span>
              ))}
            </div>
          </li>
        ))}
        {news.length === 0 && <li className="text-sm text-slate-500">News feed unavailable.</li>}
      </ul>
    </Card>
  );
}

function Methodology({ data }: { data: SteelDashboardData }) {
  const bt = data.forecast?.backtests[0];
  const sigma13 = data.forecast?.residualStdPctByHorizon[13];
  return (
    <Card title="Methodology & caveats" subtitle="What this dashboard is — and is not">
      <div className="grid gap-4 text-sm text-slate-600 md:grid-cols-3">
        <div>
          <p className="font-semibold text-slate-800">Data</p>
          <ul className="mt-1 list-disc space-y-1 pl-4">
            <li>Price: CME US Midwest HRC index futures (HRC=F), front month, USD per short ton, weekly closes, 2 years.</li>
            <li>Drivers: Vale (iron-ore proxy), copper, WTI, US dollar index, FXI (China demand proxy), SLX steel-equity ETF.</li>
            <li>Official cross-check: BLS PPI steel mill products via FRED (monthly, lagging).</li>
            <li>Qualitative: Google News headlines scored with a price-direction lexicon; GDELT global news tone.</li>
            <li>All feeds keyless and cached 30 minutes; sections degrade gracefully if a source is down.</li>
          </ul>
        </div>
        <div>
          <p className="font-semibold text-slate-800">Model</p>
          <ul className="mt-1 list-disc space-y-1 pl-4">
            <li>Direct multi-horizon ridge regression (4/8/13/26 weeks) on momentum, mean-reversion, and 4-week driver returns.</li>
            <li>80% intervals from per-horizon residual std{sigma13 ? ` (±${(1.2816 * sigma13).toFixed(1)}% at 13 weeks)` : ""}.</li>
            <li>Scenarios reprice ±1σ driver shocks through fitted coefficients — driver-consistent bull/bear, not just wider bands.</li>
            <li>
              Rolling-origin backtest vs naive random walk{bt ? `: model ${bt.modelMapePct}% vs naive ${bt.naiveMapePct}% MAPE (4w, ${bt.nOrigins} origins)` : ""}.
              Commodity futures are near-efficient; treat the forecast as a structured view, not alpha.
            </li>
          </ul>
        </div>
        <div>
          <p className="font-semibold text-slate-800">Caveats</p>
          <ul className="mt-1 list-disc space-y-1 pl-4">
            <li>HRC=F is the US Midwest contract — EU/Asia HRC spreads can diverge materially on trade policy.</li>
            <li>Vale and FXI are listed-equity proxies for iron ore and China demand, not the physical benchmarks (paid feeds: Platts, Fastmarkets).</li>
            <li>Headline sentiment is lexicon-based; sarcasm and context are not captured.</li>
            <li>Not investment advice; built for procurement-timing and budgeting discussions.</li>
          </ul>
        </div>
      </div>
    </Card>
  );
}

// ---------- shared bits ----------

function Card({
  title,
  subtitle,
  source,
  children,
}: {
  title: string;
  subtitle?: string;
  source?: string;
  children?: React.ReactNode;
}) {
  return (
    <div className="rounded-3xl border bg-white p-5 shadow-sm">
      <div className="mb-4">
        <h3 className="text-lg font-semibold">{title}</h3>
        {subtitle && <p className="text-sm text-slate-500">{subtitle}</p>}
      </div>
      {children}
      {source && <p className="mt-3 text-xs text-slate-400">Source: {source}</p>}
    </div>
  );
}

function Kpi({ title, value, sub, tone }: { title: string; value: string; sub: string; tone: "up" | "down" | "neutral" }) {
  const color = tone === "up" ? GREEN : tone === "down" ? RED : "#334155";
  return (
    <div className="rounded-3xl border bg-white p-5 shadow-sm">
      <p className="text-sm text-slate-500">{title}</p>
      <p className="mt-3 text-2xl font-semibold tracking-tight" style={{ color }}>
        {value}
      </p>
      <p className="mt-2 text-sm font-medium text-slate-600">{sub}</p>
    </div>
  );
}

function SentimentBadge({ value }: { value: number }) {
  const label = value > 0.2 ? "bullish" : value < -0.2 ? "bearish" : "neutral";
  const color = value > 0.2 ? GREEN : value < -0.2 ? RED : GRAY;
  return (
    <span className="rounded-full px-2 py-0.5 font-semibold" style={{ color, backgroundColor: `${color}1a` }}>
      {label}
    </span>
  );
}

function Badge({ label }: { label: string }) {
  return (
    <span className="rounded-full border bg-white px-3 py-1 text-xs font-medium text-slate-700 shadow-sm">{label}</span>
  );
}

function fmt(x: number): string {
  return x.toLocaleString("en-US", { maximumFractionDigits: 0 });
}

function signed(x: number | null | undefined): string {
  if (x == null) return "n/a";
  return `${x >= 0 ? "+" : ""}${x.toFixed(1)}`;
}

function toneOf(x: number | null | undefined): "up" | "down" | "neutral" {
  if (x == null) return "neutral";
  return x > 0 ? "up" : x < 0 ? "down" : "neutral";
}

function tooltipFmt(value: unknown, name: unknown): [string, string] {
  if (Array.isArray(value)) return [`$${fmt(value[0])} – $${fmt(value[1])}`, String(name)];
  return [`$${fmt(Number(value))}`, String(name)];
}
