import type { Meta, Station, YearKey } from "../types";
import { formatCompact, formatInt } from "../lib/data";
import { C, CLUSTER_COLORS, CLUSTER_NAMES } from "../lib/theme";

interface Props {
  station?: Station;
  stations: Station[];
  meta: Meta;
  year: YearKey;
  onSelect: (id: string | null) => void;
}

function sum10(v: number[], start: number) {
  return v.slice(start, start + 10).reduce((a, b) => a + b, 0);
}

export default function DetailPanel({ station, stations, meta, year, onSelect }: Props) {
  if (!station) {
    const top = [...stations].sort((a, b) => b.total - a.total).slice(0, 7);
    return (
      <aside className="detail">
        <div className="detail-head">
          <span className="eyebrow">CITY OVERVIEW</span>
          <h2>城市骑行脉搏</h2>
          <p>2019 与 2023 年 5 月，Citi Bike 的起终点与地铁接驳。</p>
        </div>
        <div className="overview-grid">
          <div className="ov-card">
            <span>2023.05 骑行</span>
            <b>{formatCompact(meta.mayTotals["2023"])}</b>
            <em className="up">+{Math.round(meta.growth * 100)}%</em>
          </div>
          <div className="ov-card">
            <span>地铁 300m 内</span>
            <b>{Math.round(meta.feederShare["2023"] * 100)}%</b>
            <em>起终点占比</em>
          </div>
          <div className="ov-card">
            <span>会员占比</span>
            <b>{Math.round(meta.memberShare["2023"] * 100)}%</b>
            <em>2023.05</em>
          </div>
          <div className="ov-card">
            <span>最忙时刻</span>
            <b>{meta.peakHour}:00</b>
            <em>全周峰值</em>
          </div>
        </div>
        <div className="detail-section">
          <div className="section-title">
            <h3>最繁忙站点</h3>
            <span>按端点量</span>
          </div>
          <div className="top-stations">
            {top.map((s, i) => (
              <button key={s.id} className="top-row" onClick={() => onSelect(s.id)}>
                <span className="rank">{String(i + 1).padStart(2, "0")}</span>
                <span className="name">
                  {s.name}
                  <em>{s.borough} · {s.nearSubway ? "地铁 300m 内" : `${Math.round(s.distSubway)}m`}</em>
                </span>
                <b>{formatCompact(s.total)}</b>
              </button>
            ))}
          </div>
        </div>
        <div className="detail-hint">
          <span className="dot" />
          点击地图站点，查看 24 小时画像与目的地
        </div>
      </aside>
    );
  }

  const p19 = sum10(station.v, 0);
  const p23 = sum10(station.v, 10);
  const growth = p19 > 0 ? p23 / p19 - 1 : 0;
  const profile19 = station.profile[0];
  const profile23 = station.profile[1];
  const maxP = Math.max(1, ...profile19, ...profile23);
  const W = 268;
  const H = 92;
  const px = (h: number) => 8 + (h / 23) * (W - 16);
  const py = (v: number) => H - 8 - (v / maxP) * (H - 18);
  const path = (arr: number[]) => arr.map((v, i) => `${i ? "L" : "M"}${px(i).toFixed(1)},${py(v).toFixed(1)}`).join(" ");

  return (
    <aside className="detail">
      <button className="back-link" onClick={() => onSelect(null)}>
        ← 返回城市概览
      </button>
      <div className="station-head">
        <span className="eyebrow">STATION · {station.borough.toUpperCase()}</span>
        <h2>{station.name}</h2>
        <div className="badges">
          <span className="badge" style={{ borderColor: CLUSTER_COLORS[station.cluster], color: CLUSTER_COLORS[station.cluster] }}>
            {CLUSTER_NAMES[station.cluster] || station.clusterName}
          </span>
          {station.nearSubway && <span className="badge cyan">地铁 300m 内</span>}
          {station.firstYear === 2023 && <span className="badge muted">2023 新增</span>}
        </div>
      </div>

      <div className="station-kpis">
        <div>
          <span>2023.05 端点</span>
          <b>{formatInt(p23)}</b>
          <em className={growth >= 0 ? "up" : "down"}>{growth >= 0 ? "+" : ""}{Math.round(growth * 100)}% vs 2019</em>
        </div>
        <div>
          <span>会员占比</span>
          <b>{Math.round(station.memberRatio[year === "2019" ? 0 : 1] * 100)}%</b>
          <em>{year}</em>
        </div>
        <div>
          <span>平均时长</span>
          <b>{Math.round(station.avgDuration)}<small>min</small></b>
          <em>5 月</em>
        </div>
        <div>
          <span>到地铁</span>
          <b>{Math.round(station.distSubway)}<small>m</small></b>
          <em>{station.nearSubway ? "接驳圈内" : "接驳圈外"}</em>
        </div>
      </div>

      <div className="detail-section">
        <div className="section-title">
          <h3>24 小时出发节律</h3>
          <span>
            <i className="legend-dot" style={{ background: C.cyan }} />2019
            <i className="legend-dot" style={{ background: C.amber, marginLeft: 10 }} />2023
          </span>
        </div>
        <svg viewBox={`0 0 ${W} ${H}`} className="profile-svg">
          {[0, 6, 12, 18, 23].map((h) => (
            <g key={h}>
              <line x1={px(h)} x2={px(h)} y1={6} y2={H - 8} stroke={C.lineSoft} />
              <text x={px(h)} y={H - 1} textAnchor="middle" className="axis-label">{h}</text>
            </g>
          ))}
          <path d={path(profile19)} fill="none" stroke={C.cyan} strokeWidth={2} opacity={0.9} />
          <path d={path(profile23)} fill="none" stroke={C.amber} strokeWidth={2} opacity={0.95} />
        </svg>
      </div>

      <div className="detail-section">
        <div className="section-title">
          <h3>热门目的地</h3>
          <span>5 月合计</span>
        </div>
        <div className="dest-list">
          {station.topDest.length === 0 && <div className="empty">暂无目的地记录</div>}
          {station.topDest.map((d, i) => (
            <button key={d.id} className="dest-row" onClick={() => onSelect(d.id)}>
              <span>{String(i + 1).padStart(2, "0")}</span>
              <b>{d.name}</b>
              <em>{formatInt(d.count)}</em>
            </button>
          ))}
        </div>
      </div>
    </aside>
  );
}
