import { chromium } from "playwright-core";

const file = "file:///C:/Users/18705/Documents/deepseek-harness/default-workspace/cityflow/standalone/index.htm";
const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const errors = [];
page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
page.on("pageerror", (e) => errors.push(e.message));
page.on("requestfailed", (r) => {
  if (!r.url().startsWith("blob:") && !r.url().startsWith("data:")) {
    errors.push(`REQFAIL ${r.url()} ${r.failure()?.errorText}`);
  }
});

await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(4500);
const main = await page.evaluate(() => {
  const m = window.__map;
  return {
    title: document.title,
    canvas: document.querySelectorAll("canvas.maplibregl-canvas").length,
    mapLoaded: !!m && m.loaded(),
    zoom: m ? Number(m.getZoom().toFixed(2)) : null,
    stations: m ? m.querySourceFeatures("stations").length : null,
    data: !!window.__CITYFLOW_DATA__,
  };
});
await page.screenshot({
  path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\standalone-main.png",
});

await page.goto(file + "#/lab", { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(2500);
const lab = {
  cards: await page.locator(".lab-card").count(),
  eventLines: await page.locator(".event-log div").count(),
  fps: await page.locator(".fps b").textContent().catch(() => null),
};
await page.screenshot({
  path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\standalone-lab.png",
});

console.log(JSON.stringify({ main, lab, errors }, null, 2));
await browser.close();
