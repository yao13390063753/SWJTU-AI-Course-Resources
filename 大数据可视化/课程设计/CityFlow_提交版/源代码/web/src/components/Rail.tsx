import type { Insight, Meta, PeriodKey, UserKey, YearKey } from "../types";
import { PERIODS, USERS, YEARS } from "../lib/data";

interface Props {
  meta: Meta;
  insights: Insight[];
  year: YearKey;
  setYear: (y: YearKey) => void;
  user: UserKey;
  setUser: (u: UserKey) => void;
  period: PeriodKey;
  setPeriod: (p: PeriodKey) => void;
  showHex: boolean;
  setShowHex: (v: boolean) => void;
  showSubway: boolean;
  setShowSubway: (v: boolean) => void;
  showFlows: boolean;
  setShowFlows: (v: boolean) => void;
  colorBy: "cluster" | "borough";
  setColorBy: (v: "cluster" | "borough") => void;
  onInsight: (key: string) => void;
}

export default function Rail(props: Props) {
  const {
    meta,
    insights,
    year,
    setYear,
    user,
    setUser,
    period,
    setPeriod,
    showHex,
    setShowHex,
    showSubway,
    setShowSubway,
    showFlows,
    setShowFlows,
    colorBy,
    setColorBy,
    onInsight,
  } = props;

  return (
    <aside className="rail">
      <div className="rail-scroll">
        <section className="rail-section">
          <div className="rail-title">
            <span>时间切片</span>
            <em>2019.05 vs 2023.05</em>
          </div>
          <div className="seg">
            {YEARS.map((y) => (
              <button key={y} className={year === y ? "active" : ""} onClick={() => setYear(y)}>
                {y}
              </button>
            ))}
          </div>
          <div className="pill-grid">
            {PERIODS.map((p) => (
              <button
                key={p.key}
                className={period === p.key ? "active" : ""}
                onClick={() => setPeriod(p.key)}
              >
                {p.short}
              </button>
            ))}
          </div>
          <div className="seg users">
            {USERS.map((u) => (
              <button key={u.key} className={user === u.key ? "active" : ""} onClick={() => setUser(u.key)}>
                {u.label}
              </button>
            ))}
          </div>
        </section>

        <section className="rail-section">
          <div className="rail-title">
            <span>图层</span>
            <em>WebGL · 按需加载</em>
          </div>
          <Toggle label="六边形密度网格" value={showHex} onChange={setShowHex} />
          <Toggle label="地铁站入口 · 放大" value={showSubway} onChange={setShowSubway} />
          <Toggle label="OD 弧线 · 放大/选中" value={showFlows} onChange={setShowFlows} />
          <div className="color-toggle">
            <button className={colorBy === "cluster" ? "active" : ""} onClick={() => setColorBy("cluster")}>
              按功能聚类
            </button>
            <button className={colorBy === "borough" ? "active" : ""} onClick={() => setColorBy("borough")}>
              按行政区
            </button>
          </div>
        </section>

        <section className="rail-section">
          <div className="rail-title">
            <span>数据洞察</span>
            <em>点击联动</em>
          </div>
          <div className="insight-list">
            {insights.map((it) => (
              <button key={it.key} className={`insight ${it.tone}`} onClick={() => onInsight(it.key)}>
                <span className="insight-top">
                  <em>{it.title}</em>
                  <b>{it.value}</b>
                </span>
                <span className="insight-text">{it.text}</span>
              </button>
            ))}
          </div>
        </section>

      </div>

      <div className="rail-foot">
        <div>
          <b>{meta.rawRows["2019"].toLocaleString()}</b> + <b>{meta.rawRows["2023"].toLocaleString()}</b>
          <span> 条原始行程</span>
        </div>
        <div className="src">Citi Bike NYC · MTA · NYC Open Data</div>
      </div>
    </aside>
  );
}

function Toggle({
  label,
  value,
  onChange,
}: {
  label: string;
  value: boolean;
  onChange: (v: boolean) => void;
}) {
  return (
    <button className={`toggle-row ${value ? "on" : ""}`} onClick={() => onChange(!value)}>
      <span>{label}</span>
      <i className="switch">
        <i />
      </i>
    </button>
  );
}
