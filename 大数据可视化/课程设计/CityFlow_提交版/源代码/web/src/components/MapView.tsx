import { useEffect, useMemo, useRef, useState } from "react";
import * as maplibregl from "maplibre-gl";
import type {
  DataBundle,
  Flow,
  PeriodKey,
  Station,
  UserKey,
  YearKey,
} from "../types";
import { stationValue, valueAt } from "../lib/data";
import { BOROUGH_COLORS, C, CLUSTER_COLORS } from "../lib/theme";

interface Props {
  data: DataBundle;
  year: YearKey;
  user: UserKey;
  period: PeriodKey;
  selectedId: string | null;
  onSelect: (id: string | null) => void;
  showHex: boolean;
  showSubway: boolean;
  showFlows: boolean;
  colorBy: "cluster" | "borough";
}

const EMPTY = { type: "FeatureCollection", features: [] } as any;

// MapLibre ships its worker as a separate ES module.  The normal build points
// at the copy in /public; the standalone (file://) build embeds the worker as
// a text block and turns it into a Blob URL so no external file is requested.
function configureMapWorker() {
  try {
    const tag = document.getElementById("maplibre-worker-src");
    const source = tag?.textContent?.trim();
    if (source) {
      const url = URL.createObjectURL(
        new Blob([source], { type: "text/javascript" })
      );
      (maplibregl as any).setWorkerUrl?.(url);
    } else {
      (maplibregl as any).setWorkerUrl?.("./maplibre-gl-worker.mjs");
    }
  } catch {
    /* older builds may not expose setWorkerUrl */
  }
}
configureMapWorker();

function arcsFor(flows: Flow[], year: YearKey, selectedId: string | null) {
  let list = flows
    .map((f) => ({ ...f, value: f.n[year] || 0 }))
    .filter((f) => f.value > 0);
  if (selectedId) {
    list = list.filter((f) => f.o === selectedId || f.d === selectedId);
  }
  list.sort((a, b) => b.value - a.value);
  list = list.slice(0, selectedId ? 20 : 32);

  const features = list.map((f) => {
    const mx = (f.oLng + f.dLng) / 2;
    const my = (f.oLat + f.dLat) / 2;
    const dx = f.dLng - f.oLng;
    const dy = f.dLat - f.oLat;
    const len = Math.hypot(dx, dy) || 1e-6;
    const bend = 0.18 * len;
    const cx = mx - (dy / len) * bend;
    const cy = my + (dx / len) * bend;
    const coords: [number, number][] = [];
    for (let i = 0; i <= 18; i++) {
      const t = i / 18;
      const x =
        (1 - t) * (1 - t) * f.oLng + 2 * (1 - t) * t * cx + t * t * f.dLng;
      const y =
        (1 - t) * (1 - t) * f.oLat + 2 * (1 - t) * t * cy + t * t * f.dLat;
      coords.push([x, y]);
    }
    return {
      type: "Feature",
      properties: {
        value: f.value,
        o: f.o,
        d: f.d,
        oName: f.oName,
        dName: f.dName,
      },
      geometry: { type: "LineString", coordinates: coords },
    };
  });
  return { type: "FeatureCollection", features } as any;
}

function stationFeatures(
  stations: Station[],
  year: YearKey,
  user: UserKey,
  period: PeriodKey,
  selectedId: string | null,
  colorBy: "cluster" | "borough"
) {
  const features = stations
    .map((s) => {
      const value = stationValue(s, year, user, period);
      return { s, value };
    })
    .filter((d) => d.value > 0)
    .map(({ s, value }) => ({
      type: "Feature",
      properties: {
        id: s.id,
        name: s.name,
        value,
        cluster: s.cluster,
        borough: s.borough,
        near: s.nearSubway,
        dist: s.distSubway,
        member: s.memberRatio[year === "2019" ? 0 : 1],
        selected: s.id === selectedId,
        colorBy,
      },
      geometry: { type: "Point", coordinates: [s.lng, s.lat] },
    }));
  return { type: "FeatureCollection", features } as any;
}

function hexFeatures(fc: any, year: YearKey, user: UserKey, period: PeriodKey) {
  const features = (fc?.features || [])
    .map((f: any) => {
      const value = valueAt(f.properties.v, year, user, period);
      return {
        ...f,
        properties: { ...f.properties, value },
      };
    })
    .filter((f: any) => f.properties.value > 0);
  return { type: "FeatureCollection", features } as any;
}

function maxOf(fc: any) {
  let m = 0;
  for (const f of fc?.features || []) m = Math.max(m, f.properties.value || 0);
  return m;
}

export default function MapView({
  data,
  year,
  user,
  period,
  selectedId,
  onSelect,
  showHex,
  showSubway,
  showFlows,
  colorBy,
}: Props) {
  const ref = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<maplibregl.Map | null>(null);
  const [ready, setReady] = useState(false);
  const [hover, setHover] = useState<{
    x: number;
    y: number;
    name: string;
    value: number;
    borough: string;
    near: boolean;
    dist: number;
  } | null>(null);

  const stationsFC = useMemo(
    () => stationFeatures(data.stations, year, user, period, selectedId, colorBy),
    [data.stations, year, user, period, selectedId, colorBy]
  );
  const h8 = useMemo(
    () => hexFeatures(data.hex8, year, user, period),
    [data.hex8, year, user, period]
  );
  const h9 = useMemo(
    () => hexFeatures(data.hex9, year, user, period),
    [data.hex9, year, user, period]
  );
  const flowsFC = useMemo(
    () => arcsFor(data.flows, year, selectedId),
    [data.flows, year, selectedId]
  );
  const subwayFC = useMemo(
    () =>
      ({
        type: "FeatureCollection",
        features: data.subway.map((s) => ({
          type: "Feature",
          properties: { name: s.name, lines: s.lines },
          geometry: { type: "Point", coordinates: [s.lng, s.lat] },
        })),
      }) as any,
    [data.subway]
  );
  const selectedFC = useMemo(() => {
    const s = data.stations.find((x) => x.id === selectedId);
    if (!s) return EMPTY;
    return {
      type: "FeatureCollection",
      features: [
        {
          type: "Feature",
          properties: { name: s.name },
          geometry: { type: "Point", coordinates: [s.lng, s.lat] },
        },
      ],
    } as any;
  }, [data.stations, selectedId]);

  // init map once
  useEffect(() => {
    if (!ref.current || mapRef.current) return;
    const map = new maplibregl.Map({
      container: ref.current,
      style: {
        version: 8,
        sources: {},
        layers: [
          {
            id: "bg",
            type: "background",
            paint: { "background-color": C.bg },
          },
        ],
      } as any,
      center: [-73.94, 40.72],
      zoom: 10.4,
      minZoom: 9.6,
      maxZoom: 16,
      attributionControl: false,
    });
    mapRef.current = map;
    (window as any).__map = map;
    map.on("error", (e: any) => {
      // eslint-disable-next-line no-console
      console.error("MAPERROR", e?.error?.message || e?.message || e);
    });

    const ro = new ResizeObserver(() => {
      try {
        map.resize();
      } catch {
        /* map may already be removed */
      }
    });
    if (ref.current) ro.observe(ref.current);

    map.on("load", () => {
      map.addSource("boroughs", {
        type: "geojson",
        data: data.boroughs,
      });
      map.addLayer({
        id: "borough-fill",
        type: "fill",
        source: "boroughs",
        paint: { "fill-color": "#101d33", "fill-opacity": 0.98 },
      });
      map.addLayer({
        id: "borough-line",
        type: "line",
        source: "boroughs",
        paint: { "line-color": "#2b4266", "line-width": 1.2 },
      });

      map.addSource("hex8", { type: "geojson", data: EMPTY });
      map.addSource("hex9", { type: "geojson", data: EMPTY });
      map.addSource("flows", { type: "geojson", data: EMPTY });
      map.addSource("subway", { type: "geojson", data: EMPTY });
      map.addSource("stations", { type: "geojson", data: EMPTY });
      map.addSource("selected", { type: "geojson", data: EMPTY });

      map.addLayer({
        id: "hex8-fill",
        type: "fill",
        source: "hex8",
        maxzoom: 11.2,
        paint: {
          "fill-color": "#0e7490",
          "fill-opacity": 0.78,
          "fill-outline-color": "rgba(8,20,36,0.42)",
        },
      });
      map.addLayer({
        id: "hex9-fill",
        type: "fill",
        source: "hex9",
        minzoom: 11.2,
        paint: {
          "fill-color": "#0e7490",
          "fill-opacity": 0.7,
          "fill-outline-color": "rgba(8,20,36,0.34)",
        },
      });
      map.addLayer({
        id: "flows-glow",
        type: "line",
        source: "flows",
        minzoom: 10.8,
        paint: {
          "line-color": "#f59e0b",
          "line-width": 7,
          "line-opacity": 0.08,
          "line-blur": 4,
        },
      });
      map.addLayer({
        id: "flows-line",
        type: "line",
        source: "flows",
        minzoom: 10.8,
        paint: {
          "line-color": "#f59e0b",
          "line-width": 1.6,
          "line-opacity": 0.75,
        },
      });
      map.addLayer({
        id: "subway",
        type: "circle",
        source: "subway",
        minzoom: 11.1,
        paint: {
          "circle-radius": 1.7,
          "circle-color": C.cyan,
          "circle-opacity": 0.38,
        },
      });
      map.addLayer({
        id: "stations",
        type: "circle",
        source: "stations",
        minzoom: 10.8,
        paint: {
          "circle-radius": 3,
          "circle-color": "#22d3ee",
          "circle-opacity": 0.85,
          "circle-stroke-color": "#0b1220",
          "circle-stroke-width": 0.8,
        },
      });
      map.addLayer({
        id: "selected-halo",
        type: "circle",
        source: "selected",
        paint: {
          "circle-radius": 15,
          "circle-color": "rgba(251,191,36,0.10)",
          "circle-stroke-color": "#fbbf24",
          "circle-stroke-width": 2,
        },
      });

      map.on("click", "stations", (e) => {
        const f = e.features?.[0];
        if (f) onSelect(String(f.properties?.id));
      });
      map.on("click", (e) => {
        const hits = map.queryRenderedFeatures(e.point, {
          layers: ["stations"],
        });
        if (!hits.length) onSelect(null);
      });
      map.on("mousemove", "stations", (e) => {
        const f = e.features?.[0];
        if (!f) return;
        map.getCanvas().style.cursor = "pointer";
        setHover({
          x: e.point.x,
          y: e.point.y,
          name: String(f.properties?.name || ""),
          value: Number(f.properties?.value || 0),
          borough: String(f.properties?.borough || ""),
          near: Boolean(f.properties?.near),
          dist: Number(f.properties?.dist || 0),
        });
      });
      map.on("mouseleave", "stations", () => {
        map.getCanvas().style.cursor = "";
        setHover(null);
      });

      map.addControl(
        new maplibregl.NavigationControl({ showCompass: false }),
        "bottom-right"
      );

      const fit = () => {
        try {
          map.fitBounds(
            [
              [-74.03, 40.62],
              [-73.82, 40.84],
            ],
            { padding: { top: 30, bottom: 40, left: 30, right: 30 }, duration: 0 }
          );
        } catch {
          /* map removed */
        }
      };
      fit();
      setTimeout(fit, 450);
      setReady(true);
    });

    return () => {
      ro.disconnect();
      map.remove();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // update sources
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready) return;
    const set = (id: string, fc: any) =>
      (map.getSource(id) as any | undefined)?.setData(fc);
    set("stations", stationsFC);
    set("hex8", h8);
    set("hex9", h9);
    set("flows", flowsFC);
    set("subway", subwayFC);
    set("selected", selectedFC);

    // Keep the interpolation stops strictly ascending even when a filter
    // produces an empty FeatureCollection (e.g. the /lab empty-data test).
    const max8 = Math.max(1, maxOf(h8));
    const max9 = Math.max(1, maxOf(h9));
    const hexPaint = (max: number) =>
      [
        "interpolate",
        ["linear"],
        ["get", "value"],
        0,
        "#12475a",
        max * 0.08,
        "#155e75",
        max * 0.22,
        "#0e7490",
        max * 0.45,
        "#22d3ee",
        max * 0.7,
        "#a3e635",
        max,
        "#fde68a",
      ];
    map.setPaintProperty("hex8-fill", "fill-color", hexPaint(max8) as any);
    map.setPaintProperty("hex9-fill", "fill-color", hexPaint(max9) as any);

    const maxS = Math.max(
      1,
      ...stationsFC.features.map((f: any) => f.properties.value)
    );
    map.setPaintProperty("stations", "circle-radius", [
      "interpolate",
      ["linear"],
      ["get", "value"],
      0,
      2,
      maxS * 0.12,
      4,
      maxS * 0.45,
      7,
      maxS,
      12,
    ] as any);
    const stationColor =
      colorBy === "borough"
        ? ([
            "match",
            ["get", "borough"],
            "Manhattan",
            BOROUGH_COLORS.Manhattan,
            "Brooklyn",
            BOROUGH_COLORS.Brooklyn,
            "Queens",
            BOROUGH_COLORS.Queens,
            "Bronx",
            BOROUGH_COLORS.Bronx,
            "Staten Island",
            BOROUGH_COLORS["Staten Island"],
            "#64748b",
          ] as any)
        : ([
            "match",
            ["get", "cluster"],
            "commuter",
            CLUSTER_COLORS.commuter,
            "feeder",
            CLUSTER_COLORS.feeder,
            "leisure",
            CLUSTER_COLORS.leisure,
            "mixed",
            CLUSTER_COLORS.mixed,
            "#64748b",
          ] as any);
    map.setPaintProperty("stations", "circle-color", stationColor);
    map.setPaintProperty("stations", "circle-stroke-color", [
      "case",
      ["==", ["get", "selected"], true],
      "#fbbf24",
      "#0b1220",
    ] as any);
    map.setPaintProperty("stations", "circle-stroke-width", [
      "case",
      ["==", ["get", "selected"], true],
      2.6,
      0.8,
    ] as any);
    map.setPaintProperty("stations", "circle-opacity", [
      "case",
      ["==", ["get", "selected"], true],
      1,
      0.86,
    ] as any);

    const maxF = Math.max(
      1,
      ...flowsFC.features.map((f: any) => f.properties.value)
    );
    map.setPaintProperty("flows-line", "line-width", [
      "interpolate",
      ["linear"],
      ["get", "value"],
      0,
      0.6,
      maxF * 0.3,
      1.6,
      maxF,
      4.2,
    ] as any);
    map.setPaintProperty("flows-glow", "line-width", [
      "interpolate",
      ["linear"],
      ["get", "value"],
      0,
      3,
      maxF,
      10,
    ] as any);
  }, [ready, stationsFC, h8, h9, flowsFC, subwayFC, selectedFC, colorBy]);

  // layer visibility
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready) return;
    for (const id of ["hex8-fill", "hex9-fill"]) {
      map.setLayoutProperty(id, "visibility", showHex && !selectedId ? "visible" : "none");
    }
    map.setLayoutProperty("subway", "visibility", showSubway ? "visible" : "none");
    for (const id of ["flows-glow", "flows-line"]) {
      map.setLayoutProperty(id, "visibility", showFlows ? "visible" : "none");
    }
  }, [ready, showHex, showSubway, showFlows, selectedId]);

  // fly to selected / restore overview when selection is cleared
  const wasSelected = useRef(false);
  useEffect(() => {
    const map = mapRef.current;
    if (!map || !ready) return;
    if (!selectedId) {
      if (wasSelected.current) {
        wasSelected.current = false;
        map.easeTo({ center: [-73.94, 40.72], zoom: 10.4, duration: 700 });
      }
      return;
    }
    const s = data.stations.find((x) => x.id === selectedId);
    if (!s) return;
    wasSelected.current = true;
    map.easeTo({
      center: [s.lng, s.lat],
      zoom: Math.max(map.getZoom(), 13.2),
      duration: 650,
    });
  }, [selectedId, ready, data.stations]);

  return (
    <div className="map-shell">
      <div ref={ref} className="map-canvas" />
      <div className="map-vignette" />
      <div className="map-caption">
        <span className="live-dot" />
        <span>
          {year} 年{year === "2023" ? " 5 月" : " 5 月"} ·{" "}
          {period === "all" ? "全天" : periodLabel(period)} · 起终点密度
        </span>
      </div>
      {hover && (
        <div
          className="map-tooltip"
          style={{
            left: Math.min(hover.x + 14, 520),
            top: Math.max(hover.y - 10, 10),
          }}
        >
          <strong>{hover.name}</strong>
          <div className="tt-row">
            <span>{hover.borough}</span>
            <span>{hover.near ? "地铁 300m 内" : `${Math.round(hover.dist)}m 到地铁`}</span>
          </div>
          <div className="tt-value">
            {hover.value.toLocaleString()} <em>端点</em>
          </div>
        </div>
      )}
    </div>
  );
}

function periodLabel(p: PeriodKey) {
  return (
    {
      all: "全天",
      night: "夜间",
      am: "早高峰",
      midday: "午间",
      pm: "晚高峰",
      evening: "晚间",
    } as Record<string, string>
  )[p];
}
