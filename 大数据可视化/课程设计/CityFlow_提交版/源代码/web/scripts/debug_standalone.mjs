import { chromium } from "playwright-core";

const file = "file:///C:/Users/18705/Documents/deepseek-harness/default-workspace/cityflow/standalone/index.htm";
const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--allow-file-access-from-files"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
page.on("console", (m) => console.log("CONSOLE", m.type(), m.text()));
page.on("pageerror", (e) => console.log("PAGEERROR", e.message));
await page.addInitScript(() => {
  const OW = window.Worker;
  window.Worker = function (url, opts) {
    console.log("WORKER_CREATE", String(url).slice(0, 100), JSON.stringify(opts || {}));
    const w = new OW(url, opts);
    w.addEventListener("error", (e) => console.log("WORKER_ERROR", e.message || String(e)));
    return w;
  };
});
await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(5000);
const info = await page.evaluate(() => {
  const m = window.__map;
  const src = (id) => {
    const s = m.getSource(id);
    return s ? { type: s.type, data: !!s._data, features: s._data?.features?.length ?? null } : null;
  };
  return {
    zoom: m.getZoom(),
    center: m.getCenter(),
    styleLoaded: m.isStyleLoaded(),
    loaded: m.loaded(),
    layers: m.getStyle().layers.map((l) => l.id),
    sources: Object.keys(m.getStyle().sources),
    boroughs: src("boroughs"),
    stations: src("stations"),
    workerUrl: window.maplibregl?.getWorkerUrl?.(),
  };
});
console.log(JSON.stringify(info, null, 2));
await browser.close();
