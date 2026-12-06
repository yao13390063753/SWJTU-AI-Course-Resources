export type YearKey = "2019" | "2023";
export type UserKey = "all" | "member" | "casual";
export type PeriodKey = "all" | "night" | "am" | "midday" | "pm" | "evening";

export interface Station {
  id: string;
  name: string;
  lat: number;
  lng: number;
  borough: string;
  distSubway: number;
  nearSubway: boolean;
  total: number;
  v: number[];
  profile: [number[], number[]];
  memberRatio: [number, number];
  avgDuration: number;
  topDest: { id: string; name: string; count: number }[];
  firstYear: number;
  cluster: string;
  clusterName: string;
}

export interface Flow {
  o: string;
  d: string;
  n: Record<string, number>;
  m: Record<string, number>;
  oLat: number;
  oLng: number;
  dLat: number;
  dLng: number;
  oName: string;
  dName: string;
}

export interface SubwayPoint {
  name: string;
  lat: number;
  lng: number;
  lines: string;
}

export interface Insight {
  key: string;
  title: string;
  value: string;
  text: string;
  tone: "cyan" | "lime" | "amber";
}

export interface Meta {
  generatedAt: string;
  sources: string[];
  rawRows: { "2019": number; "2023": number };
  mayTotals: { "2019": number; "2023": number };
  growth: number;
  memberShare: { "2019": number; "2023": number };
  feederShare: { "2019": number; "2023": number };
  peakHour: number;
  stations: { "2019": number; "2023": number };
  topStation: { name: string; total: number };
  sample: boolean;
}

export interface TimeData {
  mayDaily: Record<YearKey, { m: number; d: number; member: number; casual: number }[]>;
  full2019Daily: { m: number; d: number; member: number; casual: number }[];
  monthly2019: { m: number; member: number; casual: number }[];
  heat: number[][][][];
  hourly: number[][][];
  borough: { b: string; y: number; member: number; casual: number }[];
}

export interface DataBundle {
  meta: Meta;
  insights: Insight[];
  stations: Station[];
  flows: Flow[];
  hex8: any;
  hex9: any;
  subway: SubwayPoint[];
  boroughs: any;
  time: TimeData;
}
