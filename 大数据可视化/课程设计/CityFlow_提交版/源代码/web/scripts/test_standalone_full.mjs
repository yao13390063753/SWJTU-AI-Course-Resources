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

await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(4000);

await page.getByRole("button", { name: "2023", exact: true }).click();
await page.waitForTimeout(1000);
await page.screenshot({ path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\standalone-2023.png" });

await page.locator(".top-row").first().click();
await page.waitForTimeout(1800);
const detail = {
  name: await page.locator(".station-head h2").textContent().catch(() => null),
  kpi: await page.locator(".station-kpis b").first().textContent().catch(() => null),
  chart: await page.locator(".profile-svg").count(),
};
await page.screenshot({ path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\standalone-station.png" });

await page.goto(file + "#/lab", { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(2200);
const lab = {
  cards: await page.locator(".lab-card").count(),
  map: await page.locator("canvas.maplibregl-canvas").count(),
  event: await page.locator(".event-log div").count(),
};
await page.getByRole("button", { name: /模拟空数据/ }).click();
await page.waitForTimeout(800);
const empty = await page.locator(".prop-box code").textContent();
await page.screenshot({ path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\standalone-lab-empty.png" });

console.log(JSON.stringify({ detail, lab, empty, errors }, null, 2));
await browser.close();
