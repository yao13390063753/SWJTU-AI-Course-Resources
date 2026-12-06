import { useMemo } from "react";
import type { Flow, YearKey } from "../types";
import { formatInt } from "../lib/data";
import { C } from "../lib/theme";

interface Props {
  flows: Flow[];
  year: YearKey;
  selectedId: string | null;
  onSelect: (id: string | null) => void;
}

export default function FlowPanel({ flows, year, selectedId, onSelect }: Props) {
  const list = useMemo(() => {
    let rows = flows
      .map((f) => ({ ...f, value: f.n[year] || 0 }))
      .filter((f) => f.value > 0);
    if (selectedId) rows = rows.filter((f) => f.o === selectedId || f.d === selectedId);
    rows.sort((a, b) => b.value - a.value);
    return rows.slice(0, 10);
  }, [flows, year, selectedId]);

  const max = Math.max(1, ...list.map((d) => d.value));

  return (
    <div className="panel flow-panel">
      <div className="panel-head">
        <div>
          <h3>{selectedId ? "选中站点的 OD 走廊" : "城市热门 OD 走廊"}</h3>
          <p>{year} 年 5 月 · 点击任一行可定位到起点站</p>
        </div>
        <div className="mini-kpi">{list.length}<span> 条</span></div>
      </div>
      <div className="flow-list">
        {list.length === 0 && <div className="empty">当前筛选下没有 OD 记录</div>}
        {list.map((f, i) => (
          <button
            key={`${f.o}-${f.d}-${i}`}
            className={`flow-row ${f.o === selectedId ? "active" : ""}`}
            onClick={() => onSelect(f.o)}
            title={`${f.oName} → ${f.dName} · ${formatInt(f.value)} 次`}
          >
            <span className="flow-rank">{String(i + 1).padStart(2, "0")}</span>
            <span className="flow-names">
              <b>{f.oName}</b>
              <i>→</i>
              <b>{f.dName}</b>
            </span>
            <span className="flow-bar">
              <span style={{ width: `${(f.value / max) * 100}%`, background: i === 0 ? C.amber : C.cyan }} />
            </span>
            <span className="flow-value">{formatInt(f.value)}</span>
          </button>
        ))}
      </div>
    </div>
  );
}
