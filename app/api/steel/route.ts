import { NextResponse } from "next/server";
import { getSteelDashboardData } from "@/lib/steel/assemble";

export const revalidate = 1800;

export async function GET() {
  const data = await getSteelDashboardData();
  return NextResponse.json(data);
}
