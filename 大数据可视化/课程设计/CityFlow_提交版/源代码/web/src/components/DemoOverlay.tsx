interface Props {
  step: number;
  total: number;
  caption: string;
  sub: string;
  onExit: () => void;
}

export default function DemoOverlay({ step, total, caption, sub, onExit }: Props) {
  return (
    <div className="demo-overlay">
      <div className="demo-card">
        <div className="demo-top">
          <span className="demo-tag">DEMO MODE</span>
          <button onClick={onExit}>退出演示</button>
        </div>
        <div className="demo-caption">{caption}</div>
        <div className="demo-sub">{sub}</div>
        <div className="demo-progress">
          {Array.from({ length: total }, (_, i) => (
            <i key={i} className={i <= step ? "on" : ""} />
          ))}
          <span>{step + 1} / {total}</span>
        </div>
      </div>
    </div>
  );
}
