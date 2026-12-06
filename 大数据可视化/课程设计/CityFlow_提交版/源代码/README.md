# 源代码说明

## 目录

```text
源代码/
├─ pipeline/
│  └─ build_data.py          数据清洗、站点匹配、六边形聚合、JSON 导出
├─ web/
│  ├─ src/
│  │  ├─ App.tsx             主应用、全局状态、联动
│  │  ├─ components/         MapView、Rail、DetailPanel、TimePanel、
│  │  │                      ScatterPanel、FlowPanel、DemoOverlay、LabPage
│  │  ├─ lib/data.ts          数据加载与 20 维取值
│  │  ├─ lib/theme.ts         色彩与图例
│  │  ├─ styles.css           深色设计系统
│  │  └─ standalone.tsx       单文件入口（无 CSS import）
│  ├─ public/
│  │  ├─ data/                9 个聚合 JSON
│  │  └─ maplibre-gl-worker.mjs
│  ├─ scripts/                测试、截图、录制脚本
│  ├─ index.html              Vite 源码入口
│  ├─ package.json
│  ├─ vite.config.ts
│  └─ tsconfig.json
└─ standalone/
   ├─ build_index.py          把 Vite 产物、数据、Worker 组装成 index.htm
   ├─ data.js                 内嵌数据（由 9 个 JSON 生成）
   └─ worker-classic.js       MapLibre Worker（去除 export，兼容 file://）
```

## 运行开发版

```bash
cd web
npm install
npm run dev
```

## 重新生成单文件 index.htm

```bash
cd web
npm install
npm run build

cd ..
python standalone/build_index.py
```

`build_index.py` 会：

1. 读取 `web/dist/assets/index-*.js` 和 `index-*.css`；
2. 读取 `standalone/data.js` 与 `worker-classic.js`；
3. 生成根目录的 `index.htm`。

## 单文件版的关键处理

- 数据内嵌为 `window.__CITYFLOW_DATA__`，不执行 `fetch()`。
- Vite 产物以内联 `<script type="module">` 运行，避免外部 module 的 file:// 限制。
- MapLibre Worker 以 `<script type="text/plain">` 内嵌，再转成 Blob URL。
- 通过包装 `window.Worker` 强制 classic 模式：file:// 下 module worker 不可用，classic worker 可用。
- CSS 全部内联，不依赖外部资源。

## 说明

- `web/scripts/build_standalone.mjs` 是早期 esbuild 试验脚本，最终单文件版使用 Vite 产物 + `build_index.py`，可忽略。
- `web/dist/` 是开发服务器/普通构建的产物，单文件版不依赖它。
