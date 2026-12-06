import { chromium } from "playwright-core";

const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const errors = [];
page.on("console", (m) => {
  if (m.type() === "error") errors.push(m.text());
});
page.on("pageerror", (e) => errors.push(e.message));

await page.goto("http://127.0.0.1:5178/#/lab", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(3500);

const result = {
  title: await page.title(),
  cards: await page.locator(".lab-card").count(),
  eventLines: await page.locator(".event-log div").count(),
  fps: await page.locator(".fps b").textContent().catch(() => null),
  mapCanvas: await page.locator("canvas.maplibregl-canvas").count(),
  hasProps: await page.locator(".prop-box code").textContent().catch(() => null),
};

await page.getByRole("button", { name: "2023", exact: true }).click();
await page.waitForTimeout(700);
result.eventAfterYear = await page.locator(".event-log").innerText();

await page.getByRole("button", { name: /模拟空数据/ }).click();
await page.waitForTimeout(800);
result.emptyProps = await page.locator(".prop-box code").textContent();
result.emptyEvent = await page.locator(".event-log").innerText();
await page.screenshot({
  path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\lab-empty.png",
});

await page.getByRole("button", { name: /恢复数据/ }).click();
await page.waitForTimeout(700);
await page.screenshot({
  path: "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\lab-normal.png",
});

result.errors = errors;
console.log(JSON.stringify(result, null, 2));
await browser.close();
