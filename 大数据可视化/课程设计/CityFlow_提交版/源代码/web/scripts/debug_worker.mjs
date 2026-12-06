import { chromium } from "playwright-core";

const file = "file:///C:/Users/18705/Documents/deepseek-harness/default-workspace/cityflow/standalone/index.htm";
const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
page.on("console", (m) => console.log("CONSOLE", m.type(), m.text()));
page.on("pageerror", (e) => console.log("PAGEERROR", e.message));
await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(3000);

const result = await page.evaluate(async () => {
  const m = window.__map;
  const src =
    document.getElementById("maplibre-worker-src").textContent +
    '\nself.postMessage({type:"__worker_ready__"});';
  const url = URL.createObjectURL(new Blob([src], { type: "text/javascript" }));
  const messages = [];
  let err = null;
  try {
    const w = new Worker(url, { type: "module" });
    w.onmessage = (e) => messages.push(e.data);
    w.onerror = (e) => { err = e.message || String(e); };
    await new Promise((r) => setTimeout(r, 2000));
    w.terminate();
  } catch (e) {
    err = String(e);
  }
  const sourceInfo = (id) => {
    const s = m.getSource(id);
    return s ? { dataType: typeof s._data, data: JSON.stringify(s._data)?.slice(0, 180) } : null;
  };
  return {
    messages,
    err,
    station: sourceInfo("stations"),
    boro: sourceInfo("boroughs"),
  };
});
console.log(JSON.stringify(result, null, 2));
await browser.close();
