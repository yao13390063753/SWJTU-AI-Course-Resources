import { chromium } from "playwright-core";

const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
page.on("console", (m) => {
  if (m.type() === "error" || m.text().includes("MAPERROR")) console.log("CONSOLE", m.type(), m.text());
});
await page.goto("http://127.0.0.1:5178/", { waitUntil: "networkidle" });
await page.waitForTimeout(3500);
const info = await page.evaluate(() => {
  const m = window.__map;
  const s = m.getSource("hex8");
  const data = s && (s._data || s.serialize?.().data);
  const first = data?.features?.[0];
  return {
    zoom: m.getZoom(),
    sourceKeys: s ? Object.keys(s) : null,
    dataType: typeof data,
    n: data?.features?.length,
    firstProps: first?.properties,
    paint: m.getPaintProperty("hex8-fill", "fill-color"),
    vis: m.getLayoutProperty("hex8-fill", "visibility"),
    maxzoom: m.getLayer("hex8-fill").maxzoom,
    rendered: m.queryRenderedFeatures({ layers: ["hex8-fill"] }).length,
    stationRendered: m.queryRenderedFeatures({ layers: ["stations"] }).length,
  };
});
console.log(JSON.stringify(info, null, 2));
await page.evaluate(() => {
  const m = window.__map;
  m.setLayoutProperty("stations", "visibility", "none");
  m.setLayoutProperty("flows-glow", "visibility", "none");
  m.setLayoutProperty("flows-line", "visibility", "none");
  m.setLayoutProperty("subway", "visibility", "none");
});
await page.waitForTimeout(800);
await page.screenshot({ path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\hex-only.png" });
await browser.close();
