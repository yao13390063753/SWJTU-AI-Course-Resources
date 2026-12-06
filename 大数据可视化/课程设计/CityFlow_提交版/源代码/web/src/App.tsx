import { useEffect, useMemo, useState } from "react";
import MapView from "./components/MapView";
import Rail from "./components/Rail";
import DetailPanel from "./components/DetailPanel";
import TimePanel, { DailyTrend } from "./components/TimePanel";
import ScatterPanel from "./components/ScatterPanel";
import FlowPanel from "./components/FlowPanel";
import DemoOverlay from "./components/DemoOverlay";
import LabPage from "./components/LabPage";
import { formatInt, loadData, pickDemoStation, signedPct } from "./lib/data";
import { CLUSTER_COLORS, CLUSTER_NAMES } from "./lib/theme";
import type { DataBundle, PeriodKey, UserKey, YearKey } from "./types";

type Tab = "time" | "scatter" | "flows";

export default function App() {
  const [data, setData] = useState<DataBundle | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [hash, setHash] = useState(window.location.hash);

  const [year, setYear] = useState<YearKey>("2019");
  const [user, setUser] = useState<UserKey>("all");
  const [period, setPeriod] = useState<PeriodKey>("all");
  const [selected, setSelected] = useState<string | null>(null);
  const [tab, setTab] = useState<Tab>("time");
  const [showHex, setShowHex] = useState(true);
  const [showSubway, setShowSubway] = useState(true);
  const [showFlows, setShowFlows] = useState(true);
  const [colorBy, setColorBy] = useState<"cluster" | "borough">("cluster");

  const [demo, setDemo] = useState(false);
  const [step, setStep] = useState(0);

  useEffect(() => {
    const onHash = () => setHash(window.location.hash);
    window.addEventListener("hashchange", onHash);
    return () => window.removeEventListener("hashchange", onHash);
  }, []);

  useEffect(() => {
    loadData()
      .then(setData)
      .catch((e) => setError(String(e?.message || e)));
  }, []);

  const demoStation = useMemo(
    () => (data ? pickDemoStation(data.stations) : undefined),
    [data]
  );

  useEffect(() => {
    if (!demo) return;
    setStep(0);
  }, [demo]);

  useEffect(() => {
    if (!demo) return;
    switch (step) {
      case 0:
        setYear("2019");
        setPeriod("all");
        setUser("all");
        setSelected(null);
        break;
      case 1:
        setPeriod("am");
        setSelected(null);
        break;
      case 2:
        setYear("2019");
        setPeriod("am");
        setSelected(demoStation?.id || null);
        break;
      case 3:
        setYear("2023");
        setPeriod("all");
        setSelected(null);
        break;
      case 4:
        setUser("casual");
        setPeriod("midday");
        setSelected(null);
        break;
    }
    const t = setTimeout(() => {
      if (step >= 4) setDemo(false);
      else setStep((s) => s + 1);
    }, 5200);
    return () => clearTimeout(t);
  }, [demo, step, demoStation]);

  if (hash === "#/lab" && data) {
    return <LabPage data={data} onBack={() => (window.location.hash = "")} />;
  }

  if (error) {
    return (
      <div className="loading-screen">
        <div className="load-mark error">!</div>
        <h1>数据加载失败</h1>
        <p>{error}</p>
        <p className="dim">请确认 web/public/data 下的 JSON 已生成，并通过 Vite 启动。</p>
      </div>
    );
  }

  if (!data) {
    return (
      <div className="loading-screen">
        <div className="load-mark">
          <i />
          <i />
          <i />
        </div>
        <h1>CityFlow</h1>
        <p>正在装载 {formatInt(20518525)} 条骑行记录…</p>
        <div className="loading-bar"><span /></div>
      </div>
    );
  }

  const selectedStation = data.stations.find((s) => s.id === selected);
  const caption =
    step === 0
      ? `2019 年 5 月 · ${formatInt(data.meta.mayTotals["2019"])} 次骑行`
      : step === 1
      ? "早高峰 7–10 点，通勤方向开始集中"
      : step === 2
      ? `${demoStation?.name || "地铁站周边"} · 300m 接驳圈`
      : step === 3
      ? `2023 年 5 月 · 骑行量 ${signedPct(data.meta.growth, 0)}`
      : "单次用户与会员，画出两种城市节奏";
  const sub =
    step === 0
      ? "2019 全年 2050 万条行程，5 月切片用于同月对比"
      : step === 1
      ? "切换时段，观察地图密度与 OD 弧线的变化"
      : step === 2
      ? "点击站点，右侧查看 24 小时画像与热门目的地"
      : step === 3
      ? "城市网络扩张，骑行量接近 2019 年同期的 1.8 倍"
      : "会员双峰通勤，单次用户周末与午后更强";

  return (
    <div className="app">
      <header className="topbar">
        <div className="brand">
          <div className="brand-mark">
            <span />
            <span />
            <span />
          </div>
          <div>
            <h1>CityFlow</h1>
            <p>城市骑行脉搏 · 时空可视分析</p>
          </div>
        </div>
        <div className="top-status">
          <span className="chip">
            <i className="live-dot" /> {year}.05
          </span>
          <span className="chip">{period === "all" ? "全天" : periodLabel(period)}</span>
          <span className="chip">{user === "all" ? "全部用户" : user === "member" ? "会员" : "单次"}</span>
          <span className="chip muted">5 BOROUGHS</span>
        </div>
        <div className="top-actions">
          <button className="btn ghost" onClick={() => setDemo(true)}>
            <i className="play" /> 演示模式
          </button>
          <a className="btn ghost" href="#/lab">组件测试台</a>
          <span className="data-pill">
            <b>{formatInt(data.meta.rawRows["2019"] + data.meta.rawRows["2023"])}</b>
            <em>原始行程</em>
          </span>
        </div>
      </header>

      <Rail
        meta={data.meta}
        insights={data.insights}
        year={year}
        setYear={setYear}
        user={user}
        setUser={setUser}
        period={period}
        setPeriod={setPeriod}
        showHex={showHex}
        setShowHex={setShowHex}
        showSubway={showSubway}
        setShowSubway={setShowSubway}
        showFlows={showFlows}
        setShowFlows={setShowFlows}
        colorBy={colorBy}
        setColorBy={setColorBy}
        onInsight={(key) => {
          if (key === "growth") {
            setYear("2023");
            setTab("time");
          } else if (key === "feeder") {
            setShowSubway(true);
            setPeriod("am");
            setTab("scatter");
          } else {
            setUser("member");
            setTab("time");
          }
        }}
      />

      <section className="map-area">
        <MapView
          data={data}
          year={year}
          user={user}
          period={period}
          selectedId={selected}
          onSelect={setSelected}
          showHex={showHex}
          showSubway={showSubway}
          showFlows={showFlows}
          colorBy={colorBy}
        />
        <div className="map-frame" />
        <div className="map-badge tl">
          <span>NEW YORK CITY</span>
          <b>40.73°N / 73.95°W</b>
        </div>
        <div className="map-badge tr">
          <span>HEX GRID · WEBGL</span>
          <b>{showHex ? "res 8 / 9 · 缩放显示站点" : "网格已隐藏"}</b>
        </div>
        <div className="map-legend">
          <span className="lg-title">STATION CLUSTER · 放大后</span>
          <div className="lg-items">
            {(["commuter", "feeder", "leisure", "mixed"] as const).map((k) => (
              <span key={k}><i style={{ background: CLUSTER_COLORS[k] }} />{CLUSTER_NAMES[k]}</span>
            ))}
          </div>
          <div className="lg-hex"><span>密度</span><i /><span>高</span></div>
        </div>
        <div className="map-scale">
          <i /> 5 km
        </div>
      </section>

      <DetailPanel
        station={selectedStation}
        stations={data.stations}
        meta={data.meta}
        year={year}
        onSelect={setSelected}
      />

      <section className="bottom">
        <nav className="tabs">
          {(
            [
              ["time", "时间节律", "小时 × 星期 / 逐日"],
              ["scatter", "站点画像", "会员依赖 × 接驳"],
              ["flows", "OD 走廊", "热门起点—终点"],
            ] as const
          ).map(([k, label, sub]) => (
            <button key={k} className={tab === k ? "active" : ""} onClick={() => setTab(k)}>
              <b>{label}</b>
              <em>{sub}</em>
            </button>
          ))}
          <div className="tab-spacer" />
          <span className="bottom-note">
            原始 {formatInt(data.meta.rawRows["2019"] + data.meta.rawRows["2023"])} 条 → 聚合{" "}
            {formatInt(data.stations.length)} 个站点 · 前端按需加载
          </span>
        </nav>
        <div className="tab-body">
          {tab === "time" && (
            <div className="time-grid">
              <TimePanel time={data.time} year={year} user={user} period={period} onPeriod={setPeriod} />
              <DailyTrend time={data.time} year={year} user={user} />
            </div>
          )}
          {tab === "scatter" && (
            <ScatterPanel stations={data.stations} year={year} selectedId={selected} onSelect={setSelected} />
          )}
          {tab === "flows" && (
            <FlowPanel flows={data.flows} year={year} selectedId={selected} onSelect={setSelected} />
          )}
        </div>
      </section>

      {demo && (
        <DemoOverlay
          step={step}
          total={5}
          caption={caption}
          sub={sub}
          onExit={() => setDemo(false)}
        />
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
