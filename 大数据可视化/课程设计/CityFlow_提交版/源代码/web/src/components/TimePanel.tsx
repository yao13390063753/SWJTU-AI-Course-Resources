import { useMemo } from "react";
import type { PeriodKey, TimeData, UserKey, YearKey } from "../types";
import { formatInt } from "../lib/data";
import { C, hexColor } from "../lib/theme";

const DAYS = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"];

interface Props {
  time: TimeData;
  year: YearKey;
  user: UserKey;
  period: PeriodKey;
  onPeriod: (p: PeriodKey) => void;
}

function periodOfHour(h: number): PeriodKey {
  if (h < 7) return "night";
  if (h < 10) return "am";
  if (h < 16) return "midday";
  if (h < 20) return "pm";
  return "evening";
}

export default function TimePanel({ time, year, user, period, onPeriod }: Props) {
  const yi = year === "2019" ? 0 : 1;
  const matrix = useMemo(() => {
    return Array.from({ length: 7 }, (_, d) =>
      Array.from({ length: 24 }, (_, h) => {
        const a = time.heat[yi][0][d][h];
        const b = time.heat[yi][1][d][h];
        if (user === "member") return a;
        if (user === "casual") return b;
        return a + b;
      })
    );
  }, [time, yi, user]);

  const max = Math.max(1, ...matrix.flat());
  const cellW = 31;
  const cellH = 16;
  const gap = 2;
  const left = 38;
  const top = 20;
  const width = left + 24 * (cellW + gap) + 6;
  const height = top + 7 * (cellH + gap) + 22;

  return (
    <div className="panel time-panel">
      <div className="panel-head">
        <div>
          <h3>周节律 · 小时 × 星期</h3>
          <p>颜色越亮，骑行端点越密集；点击任一格切换时段</p>
        </div>
        <div className="heat-legend">
          <span>低</span>
          <i style={{ background: `linear-gradient(90deg, ${hexColor(0, max)}, ${hexColor(max * 0.5, max)}, ${hexColor(max, max)})` }} />
          <span>高</span>
        </div>
      </div>
      <svg viewBox={`0 0 ${width} ${height}`} className="heat-svg">
        {DAYS.map((d, i) => (
          <text key={d} x={left - 8} y={top + i * (cellH + gap) + cellH - 3} textAnchor="end" className="axis-label">
            {d}
          </text>
        ))}
        {[0, 3, 6, 9, 12, 15, 18, 21].map((h) => (
          <text key={h} x={left + h * (cellW + gap) + cellW / 2} y={height - 5} textAnchor="middle" className="axis-label">
            {h}
          </text>
        ))}
        {matrix.map((row, d) =>
          row.map((v, h) => {
            const active = period === periodOfHour(h);
            return (
              <rect
                key={`${d}-${h}`}
                x={left + h * (cellW + gap)}
                y={top + d * (cellH + gap)}
                width={cellW}
                height={cellH}
                rx={2.5}
                fill={v ? hexColor(v, max) : "#0c1424"}
                opacity={active || period === "all" ? 0.95 : 0.55}
                stroke={active ? "#fbbf24" : "rgba(7,11,22,0.6)"}
                strokeWidth={active ? 1.2 : 0.5}
                style={{ cursor: "pointer" }}
                onClick={() => onPeriod(periodOfHour(h))}
              >
                <title>{`${DAYS[d]} ${h}:00 · ${formatInt(v)} 端点`}</title>
              </rect>
            );
          })
        )}
      </svg>
    </div>
  );
}

export function DailyTrend({ time, year, user }: { time: TimeData; year: YearKey; user: UserKey }) {
  const rows = time.mayDaily[year] || [];
  const W = 520;
  const H = 150;
  const padL = 34;
  const padR = 8;
  const padT = 12;
  const padB = 22;

  const series = rows.map((r) => ({
    ...r,
    total: r.member + r.casual,
    value: user === "member" ? r.member : user === "casual" ? r.casual : r.member + r.casual,
  }));
  const max = Math.max(1, ...series.map((d) => d.value));
  const x = (d: number) => padL + ((d - 1) / 30) * (W - padL - padR);
  const y = (v: number) => H - padB - (v / max) * (H - padT - padB);

  const path = series.map((d, i) => `${i === 0 ? "M" : "L"}${x(d.d).toFixed(1)},${y(d.value).toFixed(1)}`).join(" ");
  const area = `${path} L${x(31)},${H - padB} L${x(1)},${H - padB} Z`;

  return (
    <div className="panel daily-panel">
      <div className="panel-head">
        <div>
          <h3>5 月逐日骑行</h3>
          <p>{year} 年 5 月 · {user === "all" ? "全部用户" : user === "member" ? "会员" : "单次用户"}</p>
        </div>
        <div className="mini-kpi">{formatInt(series.reduce((s, d) => s + d.value, 0))}<span> 次</span></div>
      </div>
      <svg viewBox={`0 0 ${W} ${H}`} className="daily-svg">
        {[0, 0.5, 1].map((t) => (
          <g key={t}>
            <line x1={padL} x2={W - padR} y1={padT + t * (H - padT - padB)} y2={padT + t * (H - padT - padB)} stroke={C.lineSoft} strokeWidth={1} />
            <text x={padL - 6} y={padT + t * (H - padT - padB) + 3} textAnchor="end" className="axis-label">
              {Math.round(max * (1 - t)) >= 1000 ? Math.round((max * (1 - t)) / 1000) + "k" : Math.round(max * (1 - t))}
            </text>
          </g>
        ))}
        <defs>
          <linearGradient id="dailyFill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={C.cyan} stopOpacity="0.35" />
            <stop offset="100%" stopColor={C.cyan} stopOpacity="0.02" />
          </linearGradient>
        </defs>
        <path d={area} fill="url(#dailyFill)" />
        <path d={path} fill="none" stroke={C.cyan} strokeWidth={2} />
        {series.filter((d) => d.d % 5 === 0 || d.d === 1).map((d) => (
          <text key={d.d} x={x(d.d)} y={H - 6} textAnchor="middle" className="axis-label">
            {d.d}
          </text>
        ))}
        {series.map((d) => (
          <circle key={d.d} cx={x(d.d)} cy={y(d.value)} r={2.2} fill={C.cyan}>
            <title>{`5 月 ${d.d} 日 · ${formatInt(d.value)} 次`}</title>
          </circle>
        ))}
      </svg>
    </div>
  );
}
