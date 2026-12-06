# ② 可运行组件代码

CityFlow 的所有可视化视图都是 React + TypeScript 的**受控组件**：它们不直接修改全局筛选，只通过 props 读取状态、通过回调把事件抛给 `App`。因此同一套组件既能组成主应用，也能在 `#/lab` 中单独挂载。

## 组件清单

| 组件 | 文件 | 关键 props | 事件 | 作用 |
| --- | --- | --- | --- | --- |
| `MapView` | `MapView.tsx` | `data`、`year`、`user`、`period`、`selectedId`、`showHex`、`showSubway`、`showFlows`、`colorBy` | `onSelect(id \| null)` | WebGL 地图、六边形、站点、地铁、OD 弧线、LOD |
| `Rail` | `Rail.tsx` | `year`、`user`、`period`、`showHex`、`showSubway`、`showFlows`、`colorBy`、`insights` | `setYear`、`setUser`、`setPeriod`、`setShow*`、`onInsight` | 时间切片、图层、洞察卡 |
| `DetailPanel` | `DetailPanel.tsx` | `station?`、`stations`、`meta`、`year` | `onSelect(id \| null)` | 城市概览 / 站点详情、24h 曲线、Top 目的地 |
| `TimePanel` | `TimePanel.tsx` | `time`、`year`、`user`、`period` | `onPeriod(period)` | 小时 × 星期热力图 |
| `DailyTrend` | `TimePanel.tsx` | `time`、`year`、`user` | — | 5 月逐日曲线 |
| `ScatterPanel` | `ScatterPanel.tsx` | `stations`、`year`、`selectedId` | `onSelect(id \| null)` | 会员依赖 × 接驳距离散点 |
| `FlowPanel` | `FlowPanel.tsx` | `flows`、`year`、`selectedId` | `onSelect(id \| null)` | OD 走廊排行 |
| `DemoOverlay` | `DemoOverlay.tsx` | `step`、`total`、`caption`、`sub` | `onExit()` | 五步演示字幕 |
| `LabPage` | `LabPage.tsx` | `data`、`onBack` | — | 独立组件测试台 |

## 运行

```bash
cd web
npm install
npm run dev      # http://127.0.0.1:5178/
```

生产构建：

```bash
npm run build
python -m http.server 5178 --directory dist
```

## 数据契约

组件读取 `web/public/data/*.json`：

- `stations.json`：每个站点含 `v[20]`（2 年 × 2 用户 × 5 时段）、`profile[2][24]`、`memberRatio[2]`、`topDest`。
- `hex8.json` / `hex9.json`：每个六边形含 `v[20]` 与 Polygon 边界。
- `flows.json`：`o`、`d`、`n.{2019,2023}`、起终点坐标与名称。
- `time.json`：`heat[2][2][7][24]`、`mayDaily`、`hourly`、`borough`。

20 维向量的索引公式：`(yearIndex * 2 + userIndex) * 5 + periodIndex`，前端统一由 `lib/data.ts` 的 `valueAt()` 读取。

## 设计约束

- 组件不持有全局筛选状态，避免图表之间互相调用。
- 组件不请求数据；数据由 `App` 一次性加载后下发。
- 空数组、未选中、2019-only / 2023-only 站点都必须能渲染，不抛异常。
- 所有交互回调都写入 `#/lab` 的事件日志，便于验收。
