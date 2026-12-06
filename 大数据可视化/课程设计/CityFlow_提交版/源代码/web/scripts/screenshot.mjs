import { chromium } from "playwright-core";
import fs from "fs";

const exe = "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe";
const url = "http://127.0.0.1:5178/";
const outDir = "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets";
fs.mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({
  executablePath: exe,
  headless: true,
  args: [
    "--no-sandbox",
    "--disable-gpu-sandbox",
    "--use-angle=swiftshader",
    "--enable-unsafe-swiftshader",
    "--ignore-gpu-blocklist",
  ],
});
const page = await browser.newPage({
  viewport: { width: 1440, height: 900 },
  deviceScaleFactor: 1,
});
const errors = [];
page.on("console", (msg) => {
  if (msg.type() === "error") errors.push("CONSOLE " + msg.text());
});
page.on("pageerror", (err) => errors.push("PAGEERROR " + err.message));
page.on("response", (r) => {
  if (r.status() >= 400) errors.push(`HTTP ${r.status()} ${r.url()}`);
});

await page.goto(url, { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(4500);
const title = await page.title();
const hasCanvas = await page.locator("canvas.maplibregl-canvas").count();
const kpi = await page.locator(".ov-card b").first().textContent().catch(() => null);
const mapInfo = await page.evaluate(() => {
  const m = window.__map;
  if (!m) return { error: "no map" };
  const src = (id) => {
    const s = m.getSource(id);
    const data = s && (s._data || s.serialize?.().data);
    return data?.features?.length ?? null;
  };
  return {
    zoom: Number(m.getZoom().toFixed(2)),
    center: m.getCenter().toArray().map((x) => Number(x.toFixed(3))),
    layers: m.getStyle().layers.map((l) => l.id),
    hex8: src("hex8"),
    hex9: src("hex9"),
    stations: src("stations"),
  };
});
await page.screenshot({ path: `${outDir}/screen-main.png` });

await page.getByRole("button", { name: "2023" }).click().catch(() => {});
await page.waitForTimeout(1200);
await page.getByRole("button", { name: "早高峰" }).click().catch(() => {});
await page.waitForTimeout(1200);
await page.locator(".top-row").first().click().catch(() => {});
await page.waitForTimeout(1600);
await page.screenshot({ path: `${outDir}/screen-station.png` });

await page.getByRole("button", { name: /返回城市概览/ }).click().catch(() => {});
await page.waitForTimeout(800);
await page.getByRole("button", { name: /站点画像/ }).click().catch(() => {});
await page.waitForTimeout(900);
await page.screenshot({ path: `${outDir}/screen-scatter.png` });
await page.getByRole("button", { name: /OD 走廊/ }).click().catch(() => {});
await page.waitForTimeout(900);
await page.screenshot({ path: `${outDir}/screen-flows.png` });

await page.getByRole("button", { name: /演示模式/ }).click().catch(() => {});
await page.waitForTimeout(1600);
await page.screenshot({ path: `${outDir}/screen-demo.png` });
await page.getByRole("button", { name: /退出演示/ }).click().catch(() => {});

await page.goto(url + "#/lab", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(3000);
await page.screenshot({ path: `${outDir}/screen-lab.png` });

console.log(JSON.stringify({ title, hasCanvas, kpi, mapInfo, errors }, null, 2));
await browser.close();
