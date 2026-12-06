import type { DataBundle, PeriodKey, Station, UserKey, YearKey } from "../types";

export const PERIODS: { key: PeriodKey; label: string; short: string }[] = [
  { key: "all", label: "全天", short: "全天" },
  { key: "night", label: "夜间 0–7", short: "夜间" },
  { key: "am", label: "早高峰 7–10", short: "早高峰" },
  { key: "midday", label: "午间 10–16", short: "午间" },
  { key: "pm", label: "晚高峰 16–20", short: "晚高峰" },
  { key: "evening", label: "晚间 20–24", short: "晚间" },
];

export const PERIOD_INDEX: Record<Exclude<PeriodKey, "all">, number> = {
  night: 0,
  am: 1,
  midday: 2,
  pm: 3,
  evening: 4,
};

export const YEARS: YearKey[] = ["2019", "2023"];
export const USERS: { key: UserKey; label: string }[] = [
  { key: "all", label: "全部用户" },
  { key: "member", label: "会员" },
  { key: "casual", label: "单次" },
];

export function yearIndex(y: YearKey) {
  return y === "2019" ? 0 : 1;
}

export function valueAt(
  v: number[],
  year: YearKey,
  user: UserKey,
  period: PeriodKey
): number {
  const yi = yearIndex(year);
  const users = user === "all" ? [0, 1] : [user === "member" ? 0 : 1];
  const periods =
    period === "all" ? [0, 1, 2, 3, 4] : [PERIOD_INDEX[period]];
  let total = 0;
  for (const u of users) {
    for (const p of periods) {
      total += v[(yi * 2 + u) * 5 + p] || 0;
    }
  }
  return total;
}

export function stationValue(
  s: Station,
  year: YearKey,
  user: UserKey,
  period: PeriodKey
) {
  return valueAt(s.v, year, user, period);
}

export function formatInt(n: number): string {
  return n.toLocaleString("en-US");
}

export function formatCompact(n: number): string {
  if (n >= 1_000_000) return (n / 1_000_000).toFixed(n >= 10_000_000 ? 0 : 1) + "M";
  if (n >= 1_000) return (n / 1_000).toFixed(n >= 100_000 ? 0 : 1) + "k";
  return String(Math.round(n));
}

export function formatPct(x: number, digits = 0): string {
  return (x * 100).toFixed(digits) + "%";
}

export function signedPct(x: number, digits = 0): string {
  const s = (x * 100).toFixed(digits);
  return (x >= 0 ? "+" : "") + s + "%";
}

export async function loadData(): Promise<DataBundle> {
  // Standalone build: every JSON aggregate is embedded in index.htm.
  const embedded = (window as unknown as { __CITYFLOW_DATA__?: DataBundle })
    .__CITYFLOW_DATA__;
  if (embedded) return embedded;

  const base = "./data/";
  const names = [
    "meta",
    "insights",
    "stations",
    "flows",
    "hex8",
    "hex9",
    "subway",
    "boroughs",
    "time",
  ] as const;
  const results = await Promise.all(
    names.map((n) =>
      fetch(base + n + ".json").then((r) => {
        if (!r.ok) throw new Error(`加载 ${n}.json 失败 (${r.status})`);
        return r.json();
      })
    )
  );
  const [meta, insights, stations, flows, hex8, hex9, subway, boroughs, time] =
    results;
  return { meta, insights, stations, flows, hex8, hex9, subway, boroughs, time };
}

export function pickDemoStation(stations: Station[]): Station | undefined {
  return [...stations]
    .filter((s) => s.nearSubway && s.total > 3000 && s.cluster === "commuter")
    .sort((a, b) => b.total - a.total)[0] ||
    [...stations].filter((s) => s.nearSubway).sort((a, b) => b.total - a.total)[0];
}
