'use client';
export default function MarketSizingDashboard() {
  const filters = {
    product: "Solar Glass",
    country: "India",
    region: "South Asia",
    segment: "Architectural",
    application: "Utility-scale",
    cut: "Tempered",
    metric: "USD Mn",
  };

  const kpiCards = [
    {
      title: "Market Size ($)",
      value: "$1.24B",
      change: "+12.4% vs LY",
      interactive: true,
    },
    { title: "Volume", value: "4.8M tons", change: "+8.1% vs LY" },
    { title: "Growth", value: "11.6% CAGR", change: "FY24–FY29" },
    { title: "Confidence", value: "82 / 100", change: "High confidence" },
  ];

  const splitData = [
    { name: "Premium", value: 420 },
    { name: "Mid-market", value: 510 },
    { name: "Economy", value: 310 },
  ];

  const estimationMethods = [
    {
      method: "Bottom-up",
      description: "Installed capacity × utilization × ASP by segment",
      weight: "40%",
      status: "Used",
    },
    {
      method: "Top-down",
      description: "End-market demand × material intensity × price proxy",
      weight: "25%",
      status: "Used",
    },
    {
      method: "Trade data proxy",
      description: "Imports + domestic production - exports adjustment",
      weight: "20%",
      status: "Used",
    },
    {
      method: "Company revenue triangulation",
      description: "Public company revenues mapped to product exposure",
      weight: "15%",
      status: "Used",
    },
  ];

  const drawerMethods = [
    "Bottom-up demand model",
    "Top-down market proxy",
    "Trade-data triangulation",
    "Revenue-share benchmarking",
  ];

  const formulas = [
    "Market Size = Σ (Segment demand × Segment ASP)",
    "Volume = Domestic production + Imports - Exports ± Inventory adjustment",
    "Confidence = Weighted score across source quality, method alignment, and data recency",
  ];

  const assumptions = [
    "Average selling price held flat for the base year across comparable suppliers",
    "Unorganized segment estimated using channel checks and distributor markups",
    "Trade-data HS code normalization applied for blended product categories",
    "Regional demand allocated using application-level consumption shares",
  ];

  const sourceTags = [
    "Trade Data",
    "Annual Reports",
    "Distributor Checks",
    "Expert Interviews",
    "Industry Association",
    "Import/Export Database",
  ];

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      <Dashboard />
    </div>
  );

  function Dashboard() {
    const [open, setOpen] = React.useState(true);

    return (
      <div className="flex min-h-screen w-full">
        <aside className="hidden w-[300px] shrink-0 border-r bg-white/90 p-5 lg:block">
          <div className="sticky top-0 space-y-5">
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.22em] text-slate-500">
                Market Sizing Platform
              </p>
              <h1 className="mt-2 text-2xl font-semibold tracking-tight">
                Dashboard Filters
              </h1>
              <p className="mt-1 text-sm text-slate-500">
                Select the cut, region, segment, and metric to refresh the sizing view.
              </p>
            </div>

            <div className="space-y-4">
              <FilterSelect label="Product" value={filters.product} options={["Solar Glass", "Engineered Quartz", "Polysilicon"]} />
              <FilterSelect label="Country" value={filters.country} options={["India", "UAE", "USA"]} />
              <FilterSelect label="Region" value={filters.region} options={["South Asia", "APAC", "Global"]} />
              <FilterSelect label="Segment" value={filters.segment} options={["Architectural", "Industrial", "Consumer"]} />
              <FilterSelect label="Application" value={filters.application} options={["Utility-scale", "Residential", "Commercial"]} />
              <FilterSelect label="Cut" value={filters.cut} options={["Tempered", "Annealed", "Laminated"]} />
              <FilterSelect label="Metric" value={filters.metric} options={["USD Mn", "Tons", "Units"]} />
            </div>
          </div>
        </aside>

        <main className="flex-1 p-4 md:p-6 lg:p-8">
          <div className="mx-auto max-w-7xl space-y-6">
            <div className="flex flex-col gap-3 rounded-3xl border bg-white p-5 shadow-sm md:flex-row md:items-center md:justify-between">
              <div>
                <h2 className="text-2xl font-semibold tracking-tight">Market Sizing Overview</h2>
                <p className="mt-1 text-sm text-slate-500">
                  Mock dashboard for market size estimation, method transparency, and confidence tracking.
                </p>
              </div>
              <div className="flex flex-wrap gap-2">
                <Link
                  href="/steel"
                  className="rounded-full border bg-slate-900 px-3 py-1 text-xs font-medium text-white shadow-sm hover:bg-slate-700"
                >
                  Steel Price Lab →
                </Link>
                <Badge label="Mock Data" />
                <Badge label="TypeScript UI" />
                <Badge label="Recharts" />
              </div>
            </div>

            <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
              {kpiCards.map((card) => (
                <button
                  key={card.title}
                  type="button"
                  onClick={() => card.interactive && setOpen(true)}
                  className={`rounded-3xl border bg-white p-5 text-left shadow-sm transition hover:-translate-y-0.5 hover:shadow-md ${
                    card.interactive ? "cursor-pointer ring-1 ring-transparent hover:ring-slate-200" : "cursor-default"
                  }`}
                >
                  <div className="flex items-start justify-between gap-3">
                    <div>
                      <p className="text-sm text-slate-500">{card.title}</p>
                      <p className="mt-3 text-3xl font-semibold tracking-tight">{card.value}</p>
                    </div>
                    {card.interactive && (
                      <span className="rounded-full border px-2.5 py-1 text-xs font-medium text-slate-600">
                        View logic
                      </span>
                    )}
                  </div>
                  <p className="mt-4 text-sm font-medium text-slate-600">{card.change}</p>
                </button>
              ))}
            </section>

            <section className="grid gap-6 xl:grid-cols-[1.4fr,1fr]">
              <div className="rounded-3xl border bg-white p-5 shadow-sm">
                <div className="mb-5 flex items-center justify-between">
                  <div>
                    <h3 className="text-lg font-semibold">Market split by segment</h3>
                    <p className="text-sm text-slate-500">Illustrative mix of addressable market by segment</p>
                  </div>
                </div>
                <div className="h-[320px] w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <BarChart data={splitData}>
                      <CartesianGrid vertical={false} strokeDasharray="3 3" />
                      <XAxis dataKey="name" tickLine={false} axisLine={false} />
                      <YAxis tickLine={false} axisLine={false} />
                      <Tooltip />
                      <Bar dataKey="value" radius={[10, 10, 0, 0]} />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              </div>

              <div className="rounded-3xl border bg-white p-5 shadow-sm">
                <h3 className="text-lg font-semibold">Current selection</h3>
                <p className="mt-1 text-sm text-slate-500">Summary of the active sizing cut</p>
                <div className="mt-5 grid grid-cols-2 gap-3">
                  {Object.entries(filters).map(([key, value]) => (
                    <div key={key} className="rounded-2xl bg-slate-50 p-3">
                      <p className="text-xs uppercase tracking-wide text-slate-400">{key}</p>
                      <p className="mt-1 text-sm font-medium text-slate-700">{value}</p>
                    </div>
                  ))}
                </div>
              </div>
            </section>

            <section className="rounded-3xl border bg-white p-5 shadow-sm">
              <div className="mb-5 flex items-center justify-between">
                <div>
                  <h3 className="text-lg font-semibold">Estimation methods used</h3>
                  <p className="text-sm text-slate-500">Method stack supporting the final market size output</p>
                </div>
              </div>

              <div className="overflow-x-auto">
                <table className="w-full min-w-[760px] text-left">
                  <thead>
                    <tr className="border-b text-sm text-slate-500">
                      <th className="pb-3 font-medium">Method</th>
                      <th className="pb-3 font-medium">Description</th>
                      <th className="pb-3 font-medium">Weight</th>
                      <th className="pb-3 font-medium">Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    {estimationMethods.map((row) => (
                      <tr key={row.method} className="border-b last:border-0">
                        <td className="py-4 font-medium text-slate-800">{row.method}</td>
                        <td className="py-4 text-slate-600">{row.description}</td>
                        <td className="py-4 text-slate-600">{row.weight}</td>
                        <td className="py-4">
                          <span className="rounded-full bg-slate-100 px-2.5 py-1 text-xs font-medium text-slate-700">
                            {row.status}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </section>
          </div>
        </main>

        <Drawer open={open} onClose={() => setOpen(false)}>
          <div className="space-y-6">
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.22em] text-slate-500">
                Market Size Breakdown
              </p>
              <h3 className="mt-2 text-2xl font-semibold tracking-tight">$1.24B</h3>
              <p className="mt-2 text-sm text-slate-500">
                Final triangulated market size for the selected cut.
              </p>
            </div>

            <DetailSection title="Methods used">
              <ul className="space-y-2 text-sm text-slate-600">
                {drawerMethods.map((item) => (
                  <li key={item} className="rounded-2xl bg-slate-50 px-3 py-2">{item}</li>
                ))}
              </ul>
            </DetailSection>

            <DetailSection title="Formulas">
              <ul className="space-y-2 text-sm text-slate-600">
                {formulas.map((item) => (
                  <li key={item} className="rounded-2xl border px-3 py-2">{item}</li>
                ))}
              </ul>
            </DetailSection>

            <DetailSection title="Assumptions">
              <ul className="list-disc space-y-2 pl-5 text-sm text-slate-600">
                {assumptions.map((item) => (
                  <li key={item}>{item}</li>
                ))}
              </ul>
            </DetailSection>

            <DetailSection title="Source tags">
              <div className="flex flex-wrap gap-2">
                {sourceTags.map((tag) => (
                  <Badge key={tag} label={tag} />
                ))}
              </div>
            </DetailSection>

            <DetailSection title="Confidence score">
              <div className="rounded-3xl border bg-slate-50 p-4">
                <div className="flex items-end justify-between gap-3">
                  <div>
                    <p className="text-sm text-slate-500">Confidence</p>
                    <p className="mt-1 text-3xl font-semibold tracking-tight">82 / 100</p>
                  </div>
                  <span className="rounded-full border bg-white px-3 py-1 text-xs font-medium text-slate-700">
                    High
                  </span>
                </div>
                <div className="mt-4 h-2 w-full overflow-hidden rounded-full bg-slate-200">
                  <div className="h-full w-[82%] rounded-full bg-slate-800" />
                </div>
              </div>
            </DetailSection>
          </div>
        </Drawer>
      </div>
    );
  }
}

import * as React from "react";
import Link from "next/link";
import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Sheet, SheetContent, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { ScrollArea } from "@/components/ui/scroll-area";

function FilterSelect({
  label,
  value,
  options,
}: {
  label: string;
  value: string;
  options: string[];
}) {
  return (
    <div className="space-y-2">
      <label className="text-sm font-medium text-slate-700">{label}</label>
      <Select defaultValue={value}>
        <SelectTrigger className="h-11 rounded-2xl border-slate-200 bg-white">
          <SelectValue placeholder={`Select ${label.toLowerCase()}`} />
        </SelectTrigger>
        <SelectContent>
          {options.map((option) => (
            <SelectItem key={option} value={option}>
              {option}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}

function Badge({ label }: { label: string }) {
  return (
    <span className="rounded-full border bg-white px-3 py-1 text-xs font-medium text-slate-700 shadow-sm">
      {label}
    </span>
  );
}

function DetailSection({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <section className="space-y-3">
      <h4 className="text-sm font-semibold uppercase tracking-wide text-slate-500">{title}</h4>
      {children}
    </section>
  );
}

function Drawer({
  open,
  onClose,
  children,
}: {
  open: boolean;
  onClose: () => void;
  children: React.ReactNode;
}) {
  return (
    <Sheet open={open} onOpenChange={(next) => !next && onClose()}>
      <SheetContent className="w-full border-l bg-white p-0 sm:max-w-2xl">
        <SheetHeader className="border-b px-6 py-5">
          <SheetTitle className="text-left text-lg font-semibold">Market Size Logic</SheetTitle>
        </SheetHeader>
        <ScrollArea className="h-[calc(100vh-73px)] px-6 py-6">{children}</ScrollArea>
      </SheetContent>
    </Sheet>
  );
}
