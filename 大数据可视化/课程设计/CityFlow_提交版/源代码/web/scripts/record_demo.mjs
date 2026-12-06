import { chromium } from "playwright-core";
import fs from "fs";

const out = "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\assets\\video_frames";
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });

const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
await page.goto("http://127.0.0.1:5178/", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(4500);

let i = 0;
async function snap() {
  await page.screenshot({ path: `${out}/frame_${String(i).padStart(4, "0")}.png` });
  i++;
  if (i % 20 === 0) console.log("frames", i);
}

// 1.5 s establishing shot
for (let k = 0; k < 8; k++) {
  await snap();
  await page.waitForTimeout(160);
}

// five-step demo, ~30 s of screen time
await page.getByRole("button", { name: /演示模式/ }).click();
for (let k = 0; k < 150; k++) {
  await snap();
  await page.waitForTimeout(110);
}

// closing shot
await page.getByRole("button", { name: /退出演示/ }).click().catch(() => {});
for (let k = 0; k < 8; k++) {
  await snap();
  await page.waitForTimeout(160);
}

console.log("total frames", i);
await browser.close();
