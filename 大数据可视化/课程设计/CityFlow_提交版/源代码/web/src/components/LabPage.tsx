import { useEffect, useMemo, useState } from "react";
import MapView from "./MapView";
import TimePanel from "./TimePanel";
import ScatterPanel from "./ScatterPanel";
import FlowPanel from "./FlowPanel";
import { PERIODS, USERS, YEARS } from "../lib/data";
import type { DataBundle, PeriodKey, UserKey, YearKey } from "../types";

interface Props {
  data: DataBundle;
  onBack: () => void;
}

export default function LabPage({ data, onBack }: Props) {
  const [year, setYear] = useState<YearKey>("2019");
  const [user, setUser] = useState<UserKey>("all");
  const [period, setPeriod] = useState<PeriodKey>("all");
  const [selected, setSelected] = useState<string | null>(null);
  const [showHex, setShowHex] = useState(true);
  const [showSubway, setShowSubway] = useState(true);
  const [showFlows, setShowFlows] = useState(true);
  const [empty, setEmpty] = useState(false);
  const [log, setLog] = useState<string[]>([
    "组件已挂载：MapView / TimePanel / ScatterPanel / FlowPanel",
  ]);
  const [fps, setFps] = useState(0);

  useEffect(() => {
    let raf = 0;
    let frames = 0;
    let last = performance.now();
    const loop = (t: number) => {
      frames++;
      if (t - last >= 1000) {
        setFps(Math.round((frames * 1000) / (t - last)));
        frames = 0;
        last = t;
      }
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => cancelAnimationFrame(raf);
  }, []);

  const push = (msg: string) => {
    const t = new Date().toLocaleTimeString("zh-CN", { hour12: false });
    setLog((l) => [`${t}  ${msg}`, ...l].slice(0, 14));
  };

  const emptyData = useMemo(
    () =>
      empty
        ? {
            ...data,
            stations: [],
            flows: [],
            hex8: { type: "FeatureCollection", features: [] },
            hex9: { type: "FeatureCollection", features: [] },
          }
        : data,
    [data, empty]
  );

  const selectedStation = data.stations.find((s) => s.id === selected);

  return (
    <div className="lab">
      <header className="lab-head">
        <div>
          <span className="eyebrow">COMPONENT LAB · INTERACTION TEST</span>
          <h1>CityFlow 组件交互测试台</h1>
          <p>每个可视化组件独立受控；所有交互回调写入右侧事件日志，便于验收与回归测试。</p>
        </div>
        <div className="lab-actions">
          <span className="fps">FPS <b>{fps}</b></span>
          <button className="btn ghost" onClick={onBack}>← 返回主应用</button>
        </div>
      </header>

      <div className="lab-grid">
        <section className="lab-card wide">
          <div className="lab-card-head">
            <h2>01 · MapView</h2>
            <span>WebGL / GeoJSON / 点击与悬浮</span>
          </div>
          <div className="lab-map">
            <MapView
              data={emptyData}
              year={year}
              user={user}
              period={period}
              selectedId={selected}
              onSelect={(id) => {
                setSelected(id);
                push(`MapView.onSelect(${id ? id : "null"})`);
              }}
              showHex={showHex}
              showSubway={showSubway}
              showFlows={showFlows}
              colorBy="cluster"
            />
          </div>
        </section>

        <section className="lab-card controls">
          <div className="lab-card-head">
            <h2>02 · 受控参数</h2>
            <span>props → components</span>
          </div>
          <label>年份</label>
          <div className="seg">
            {YEARS.map((y) => (
              <button key={y} className={year === y ? "active" : ""} onClick={() => { setYear(y); push(`setYear(${y})`); }}>{y}</button>
            ))}
          </div>
          <label>时段</label>
          <div className="pill-grid">
            {PERIODS.map((p) => (
              <button key={p.key} className={period === p.key ? "active" : ""} onClick={() => { setPeriod(p.key); push(`setPeriod(${p.key})`); }}>{p.short}</button>
            ))}
          </div>
          <label>用户</label>
          <div className="seg users">
            {USERS.map((u) => (
              <button key={u.key} className={user === u.key ? "active" : ""} onClick={() => { setUser(u.key); push(`setUser(${u.key})`); }}>{u.label}</button>
            ))}
          </div>
          <label>选中站点</label>
          <select value={selected || ""} onChange={(e) => { setSelected(e.target.value || null); push(`setSelected(${e.target.value || "null"})`); }}>
            <option value="">（未选择）</option>
            {[...data.stations].sort((a, b) => b.total - a.total).slice(0, 60).map((s) => (
              <option key={s.id} value={s.id}>{s.name}</option>
            ))}
          </select>
          <div className="lab-toggles">
            <button className={showHex ? "on" : ""} onClick={() => { setShowHex(!showHex); push(`showHex=${!showHex}`); }}>六边形网格</button>
            <button className={showSubway ? "on" : ""} onClick={() => { setShowSubway(!showSubway); push(`showSubway=${!showSubway}`); }}>地铁站</button>
            <button className={showFlows ? "on" : ""} onClick={() => { setShowFlows(!showFlows); push(`showFlows=${!showFlows}`); }}>OD 弧线</button>
          </div>
          <div className="lab-buttons">
            <button className="btn ghost" onClick={() => { setSelected(null); setPeriod("all"); setUser("all"); push("reset()"); }}>重置筛选</button>
            <button className={`btn ${empty ? "danger" : "ghost"}`} onClick={() => { setEmpty(!empty); push(`emptyData=${!empty}`); }}>
              {empty ? "恢复数据" : "模拟空数据"}
            </button>
          </div>
          <div className="prop-box">
            <span>当前 props</span>
            <code>{JSON.stringify({ year, user, period, selected, showHex, showSubway, showFlows, empty })}</code>
          </div>
        </section>

        <section className="lab-card wide">
          <div className="lab-card-head">
            <h2>03 · TimePanel</h2>
            <span>小时 × 星期热力图 · 点击切换时段</span>
          </div>
          <TimePanel
            time={data.time}
            year={year}
            user={user}
            period={period}
            onPeriod={(p) => { setPeriod(p); push(`TimePanel.onPeriod(${p})`); }}
          />
        </section>

        <section className="lab-card">
          <div className="lab-card-head">
            <h2>04 · Event Log</h2>
            <span>回调验收</span>
          </div>
          <div className="event-log">
            {log.map((l, i) => <div key={i}>{l}</div>)}
          </div>
        </section>

        <section className="lab-card wide">
          <div className="lab-card-head">
            <h2>05 · ScatterPanel</h2>
            <span>高维站点画像 · 点击联动</span>
          </div>
          <ScatterPanel
            stations={empty ? [] : data.stations}
            year={year}
            selectedId={selected}
            onSelect={(id) => { setSelected(id); push(`ScatterPanel.onSelect(${id || "null"})`); }}
          />
        </section>

        <section className="lab-card">
          <div className="lab-card-head">
            <h2>06 · FlowPanel</h2>
            <span>OD 走廊 · 点击定位</span>
          </div>
          <FlowPanel
            flows={empty ? [] : data.flows}
            year={year}
            selectedId={selected}
            onSelect={(id) => { setSelected(id); push(`FlowPanel.onSelect(${id || "null"})`); }}
          />
        </section>

        <section className="lab-card">
          <div className="lab-card-head">
            <h2>07 · 边界用例</h2>
            <span>空数据 / 极端筛选</span>
          </div>
          <ul className="check-list">
            <li>空数据：MapView / ScatterPanel / FlowPanel 均显示空状态，不抛异常</li>
            <li>未选择站点：DetailPanel 显示城市概览</li>
            <li>2019-only 站点：2023 计数为 0，详情显示“2023 新增”/增长缺省</li>
            <li>时段无数据：地图与散点过滤后为空，筛选器仍可恢复</li>
            <li>窗口缩放：ResizeObserver 触发 map.resize()，不产生空白画布</li>
          </ul>
          <div className="selected-readout">
            {selectedStation ? (
              <>
                <span>当前选中</span>
                <b>{selectedStation.name}</b>
                <em>{selectedStation.borough} · {Math.round(selectedStation.distSubway)}m</em>
              </>
            ) : (
              <span className="dim">未选择站点</span>
            )}
          </div>
        </section>
      </div>
    </div>
  );
}
