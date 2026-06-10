import { getSteelDashboardData } from "@/lib/steel/assemble";
import { SteelDashboard } from "@/components/steel/steel-dashboard";

export const revalidate = 1800; // refresh live data every 30 minutes
export const metadata = {
  title: "Steel Price Lab — live prices, drivers, and forecast",
  description:
    "Live US HRC steel price dashboard: prices, macro drivers, news sentiment, and a driver-based forecast with honest backtesting.",
};

export default async function SteelPage() {
  const data = await getSteelDashboardData();
  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      <SteelDashboard data={data} />
    </div>
  );
}
