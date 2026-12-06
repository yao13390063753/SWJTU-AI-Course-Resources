import { useMemo } from "react";
import type { Station, YearKey } from "../types";
import { C, CLUSTER_COLORS, CLUSTER_NAMES } from "../lib/theme";
import { formatInt } from "../lib/data";

interface Props {
  stations: Station[];
  year: YearKey;
  selectedId: string | null;
  onSelect: (id: string | null) => void;
}

export default function ScatterPanel({ stations, year, selectedId, onSelect }: Props) {
  const yi = year === "2019" ? 0 : 1;
  const W = 1180;
  const H = 136;
  const padL = 44;
  const padR = 14;
  const padT = 12;
  const padB = 26;

  const points = useMemo(
    () =>
      stations
        .filter((s) => s.total >= 60)
        .map((s) => ({
          s,
          x: s.memberRatio[yi],
          y: Math.min(1300, s.distSubway),
          r: Math.max(2, Math.min(8, Math.sqrt(s.total) / 34)),
        })),
    [stations, yi]
  );

  const maxTotal = Math.max(...points.map((p) => p.s.total), 1);
  const x = (v: number) => padL + v * (W - padL - padR);
  const y = (v: number) => H - padB - (v / 1300) * (H - padT - padB);

  return (
    <div className="panel scatter-panel">
      <div className="panel-head">
        <div>
          <h3>站点画像 · 会员依赖 × 接驳距离</h3>
          <p>点越大越繁忙；点击站点可在右侧查看详情</p>
        </div>
        <div className="scatter-legend">
          {(["commuter", "feeder", "leisure", "mixed"] as const).map((k) => (
            <span key={k}>
              <i style={{ background: CLUSTER_COLORS[k] }} />
              {CLUSTER_NAMES[k]}
            </span>
          ))}
        </div>
      </div>
      <svg viewBox={`0 0 ${W} ${H}`} className="scatter-svg">
        {[0, 0.25, 0.5, 0.75, 1].map((t) => (
          <g key={t}>
            <line x1={x(t)} x2={x(t)} y1={padT} y2={H - padB} stroke={C.lineSoft} strokeWidth={1} />
            <text x={x(t)} y={H - 8} textAnchor="middle" className="axis-label">
              {Math.round(t * 100)}%
            </text>
          </g>
        ))}
        <line x1={padL} x2={W - padR} y1={y(300)} y2={y(300)} stroke={C.amber} strokeDasharray="4 4" strokeWidth={1} opacity={0.6} />
        <text x={W - padR} y={y(300) - 4} textAnchor="end" className="axis-label" fill={C.amber}>
          300m 接驳圈
        </text>
        {[0, 300, 650, 1000, 1300].map((d) => (
          <text key={d} x={padL - 6} y={y(d) + 3} textAnchor="end" className="axis-label">
            {d}m
          </text>
        ))}
        <text x={padL - 30} y={padT + 8} className="axis-title" transform={`rotate(-90 ${padL - 30} ${padT + 8})`}>
          到地铁距离
        </text>
        <text x={(padL + W - padR) / 2} y={H - 1} textAnchor="middle" className="axis-title">
          会员骑行占比
        </text>
        {points.map((p) => {
          const selected = p.s.id === selectedId;
          return (
            <circle
              key={p.s.id}
              cx={x(p.x)}
              cy={y(p.y)}
              r={selected ? p.r + 3 : p.r}
              fill={CLUSTER_COLORS[p.s.cluster] || C.dim}
              opacity={selected ? 1 : 0.72}
              stroke={selected ? C.amber : "rgba(7,11,22,0.8)"}
              strokeWidth={selected ? 2 : 0.6}
              style={{ cursor: "pointer" }}
              onClick={() => onSelect(p.s.id)}
            >
              <title>{`${p.s.name} · ${p.s.borough}\n会员占比 ${(p.x * 100).toFixed(1)}% · 距地铁 ${Math.round(p.s.distSubway)}m\n端点量 ${formatInt(p.s.total)}`}</title>
            </circle>
          );
        })}
      </svg>
      <div className="size-note">
        点大小 ∝ 端点量（最大 {formatInt(maxTotal)}）
      </div>
    </div>
  );
}
