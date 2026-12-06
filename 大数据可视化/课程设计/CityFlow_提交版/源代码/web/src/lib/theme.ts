export const C = {
  bg: "#070b16",
  panel: "#0b1222",
  panel2: "#0e1830",
  line: "#1d2b47",
  lineSoft: "#16223a",
  text: "#e8eef9",
  dim: "#8fa3c0",
  faint: "#5b6d88",
  cyan: "#22d3ee",
  cyanDeep: "#0891b2",
  lime: "#a3e635",
  amber: "#f59e0b",
  pink: "#fb7185",
  violet: "#a78bfa",
  blue: "#60a5fa",
};

export const BOROUGH_COLORS: Record<string, string> = {
  Manhattan: "#22d3ee",
  Brooklyn: "#a3e635",
  Queens: "#f59e0b",
  Bronx: "#fb7185",
  "Staten Island": "#a78bfa",
  Other: "#64748b",
};

export const CLUSTER_COLORS: Record<string, string> = {
  commuter: "#22d3ee",
  feeder: "#a3e635",
  leisure: "#f59e0b",
  mixed: "#a78bfa",
  sparse: "#64748b",
};

export const CLUSTER_NAMES: Record<string, string> = {
  commuter: "通勤型",
  feeder: "接驳型",
  leisure: "休闲型",
  mixed: "混合型",
  sparse: "稀疏型",
};

export const HEX_STOPS = [
  "#0a1626",
  "#0e4f63",
  "#0e7490",
  "#22d3ee",
  "#a3e635",
  "#fde68a",
];

export function hexColor(value: number, max: number): string {
  if (max <= 0) return HEX_STOPS[0];
  const t = Math.max(0, Math.min(1, Math.sqrt(value / max)));
  const idx = t * (HEX_STOPS.length - 1);
  const i = Math.floor(idx);
  const f = idx - i;
  if (i >= HEX_STOPS.length - 1) return HEX_STOPS[HEX_STOPS.length - 1];
  return mix(HEX_STOPS[i], HEX_STOPS[i + 1], f);
}

function mix(a: string, b: string, t: number) {
  const pa = parse(a);
  const pb = parse(b);
  const r = Math.round(pa[0] + (pb[0] - pa[0]) * t);
  const g = Math.round(pa[1] + (pb[1] - pa[1]) * t);
  const bl = Math.round(pa[2] + (pb[2] - pa[2]) * t);
  return `rgb(${r},${g},${bl})`;
}

function parse(hex: string): [number, number, number] {
  const h = hex.replace("#", "");
  return [
    parseInt(h.slice(0, 2), 16),
    parseInt(h.slice(2, 4), 16),
    parseInt(h.slice(4, 6), 16),
  ];
}
