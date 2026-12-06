import { chromium } from "playwright-core";

const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const errors = [];
page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
page.on("pageerror", (e) => errors.push(e.message));

await page.goto("http://127.0.0.1:5179/", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(3500);
const main = {
  title: await page.title(),
  canvas: await page.locator("canvas.maplibregl-canvas").count(),
  kpi: await page.locator(".ov-card b").first().textContent().catch(() => null),
};
await page.goto("http://127.0.0.1:5179/#/lab", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(2500);
const lab = {
  cards: await page.locator(".lab-card").count(),
  eventLines: await page.locator(".event-log div").count(),
  fps: await page.locator(".fps b").textContent().catch(() => null),
};
console.log(JSON.stringify({ main, lab, errors }, null, 2));
await browser.close();
