# -*- coding: utf-8 -*-
"""Assemble a single-file index.htm that works from file:// (no server)."""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HERE = os.path.join(ROOT, "standalone")

import glob
css_path = sorted(glob.glob(os.path.join(ROOT, "web", "dist", "assets", "index-*.css")))[-1]
js_path = sorted(glob.glob(os.path.join(ROOT, "web", "dist", "assets", "index-*.js")))[-1]
css = open(css_path, encoding="utf-8").read()
worker = open(
    os.path.join(HERE, "worker-classic.js"),
    encoding="utf-8",
).read()
data = open(os.path.join(HERE, "data.js"), encoding="utf-8").read()
app = open(js_path, encoding="utf-8").read()

for name, text in (("css", css), ("worker", worker), ("data", data), ("app", app)):
    if "</script" in text.lower() and name != "css":
        raise SystemExit(f"unsafe </script in {name}")
    if "</style" in text.lower() and name == "css":
        raise SystemExit("unsafe </style in css")

html = f"""<!doctype html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<meta name="color-scheme" content="dark" />
<meta name="description" content="CityFlow — Citi Bike NYC 千万级骑行时空可视分析系统" />
<title>CityFlow · 城市骑行脉搏</title>
<style>
{css}
#boot {{ position: fixed; inset: 0; display: flex; align-items: center; justify-content: center;
  background: #070b16; color: #8fa3c0; font: 14px "Microsoft YaHei", sans-serif; z-index: 999999; }}
</style>
</head>
<body>
<div id="root"><div id="boot">CityFlow 正在加载…</div></div>
<noscript>请启用浏览器 JavaScript 后重新打开本页面。</noscript>

<!-- Under file://, module workers are blocked but classic workers work.
     Force classic mode for MapLibre's worker creation. -->
<script>
(function () {{
  var NativeWorker = window.Worker;
  if (!NativeWorker) return;
  function ClassicWorker(url, options) {{
    var opts = Object.assign({{}}, options || {{}});
    opts.type = "classic";
    return new NativeWorker(url, opts);
  }}
  ClassicWorker.prototype = NativeWorker.prototype;
  window.Worker = ClassicWorker;
}})();
</script>

<!-- MapLibre worker source, turned into a Blob URL by the app. -->
<script type="text/plain" id="maplibre-worker-src">
{worker}
</script>

<!-- All 9 JSON aggregates, embedded so no fetch() is needed under file://. -->
<script>
{data}
</script>

<!-- React + MapLibre application bundle (inline module, no external request). -->
<script type="module">
{app}
</script>
</body>
</html>
"""

out = os.path.join(HERE, "index.htm")
open(out, "w", encoding="utf-8").write(html)
print("wrote", out, round(os.path.getsize(out) / 1e6, 2), "MB")


