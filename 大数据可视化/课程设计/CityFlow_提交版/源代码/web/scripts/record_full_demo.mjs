import { chromium } from "playwright-core";
import fs from "fs";

const root = "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow";
const frames = `${root}\\assets\\video_frames_full`;
const cards = `${root}\\assets\\video_cards`;
fs.rmSync(frames, { recursive: true, force: true });
fs.mkdirSync(frames, { recursive: true });

let i = 0;
function copyCard(name, times) {
  for (let k = 0; k < times; k++) {
    fs.copyFileSync(`${cards}\\${name}.png`, `${frames}\\frame_${String(i).padStart(4, "0")}.png`);
    i++;
  }
}
copyCard("title", 12);

const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
await page.goto("http://127.0.0.1:5178/", { waitUntil: "networkidle", timeout: 60000 });
await page.waitForTimeout(4500);

await page.evaluate(() => {
  const style = document.createElement("style");
  style.textContent = `
    #demo-cursor{position:fixed;z-index:99999;width:18px;height:18px;border:2px solid #22d3ee;
      border-radius:50%;background:rgba(34,211,238,.16);pointer-events:none;
      transform:translate(-50%,-50%);box-shadow:0 0 14px rgba(34,211,238,.6);
      transition:left .07s linear,top .07s linear}
    #video-caption{position:fixed;z-index:99998;top:72px;left:50%;transform:translateX(-50%);
      background:rgba(8,14,27,.94);border:1px solid #2a4664;color:#e8eef9;
      padding:9px 16px;border-radius:8px;font:13px/1.4 "Microsoft YaHei",sans-serif;
      pointer-events:none;box-shadow:0 10px 30px rgba(0,0,0,.45);white-space:nowrap}
  `;
  document.head.appendChild(style);
  const c = document.createElement("div");
  c.id = "demo-cursor";
  document.body.appendChild(c);
  const cap = document.createElement("div");
  cap.id = "video-caption";
  document.body.appendChild(cap);
  window.__setCaption = (t) => { cap.textContent = t; };
  document.addEventListener("mousemove", (e) => {
    c.style.left = e.clientX + "px";
    c.style.top = e.clientY + "px";
  });
});
await page.mouse.move(760, 430, { steps: 8 });

async function snap() {
  await page.screenshot({ path: `${frames}/frame_${String(i).padStart(4, "0")}.png` });
  i++;
  if (i % 40 === 0) console.log("frames", i);
}
async function hold(ms) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    await snap();
    await page.waitForTimeout(80);
  }
}
async function caption(t) {
  await page.evaluate((x) => window.__setCaption?.(x), t);
}
async function moveEl(loc) {
  const box = await loc.boundingBox().catch(() => null);
  if (box) {
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2, { steps: 10 });
    await page.waitForTimeout(160);
  }
}
async function clickEl(loc) {
  await moveEl(loc);
  await loc.click();
  await page.waitForTimeout(500);
}

// ① overview
await caption("① 城市总览：2019 年 5 月，六边形密度显示骑行热点");
await hold(2500);

// ② year comparison
await caption("② 切换年份：2023 年 5 月，骑行量较 2019 年同期 +79.4%");
await clickEl(page.getByRole("button", { name: "2023", exact: true }));
await hold(2200);

// ③ periods
await caption("③ 切换时段：早高峰 → 晚高峰");
await clickEl(page.getByRole("button", { name: "早高峰", exact: true }));
await hold(1600);
await clickEl(page.getByRole("button", { name: "晚高峰", exact: true }));
await hold(1800);
await clickEl(page.getByRole("button", { name: "全天", exact: true }));
await hold(800);

// ④ color by borough
await caption("④ 切换配色：按行政区观察站点分布");
await clickEl(page.getByRole("button", { name: "按行政区", exact: true }));
await hold(1400);
await clickEl(page.getByRole("button", { name: "按功能聚类", exact: true }));
await hold(800);

// ⑤ enter station scale via the busiest-station list (camera flight)
await caption("⑤ 站点级：点击最繁忙站点，地图飞行到 13 级");
await clickEl(page.locator(".top-row").first());
await hold(2500);

// ⑥ click another station on the map, at the same scale
await caption("⑥ 地图点击任意站点，右侧详情同步联动");
const pt = await page.evaluate(() => {
  const m = window.__map;
  const feats = m.querySourceFeatures("stations");
  if (!feats || !feats.length) return null;
  const center = m.project(m.getCenter());
  let best = null;
  let bd = 1e9;
  for (const f of feats) {
    const p = m.project(f.geometry.coordinates);
    const d = Math.hypot(p.x - center.x, p.y - center.y);
    if (d > 70 && d < 230 && d < bd) { bd = d; best = f; }
  }
  if (!best) {
    for (const f of feats) {
      const p = m.project(f.geometry.coordinates);
      const d = Math.hypot(p.x - center.x, p.y - center.y);
      if (d < bd) { bd = d; best = f; }
    }
  }
  const p = m.project(best.geometry.coordinates);
  const r = m.getCanvas().getBoundingClientRect();
  return { x: r.left + p.x, y: r.top + p.y, name: best.properties.name };
});
if (pt) {
  await page.mouse.move(pt.x, pt.y, { steps: 12 });
  await page.waitForTimeout(900);
  await hold(1000);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(1000);
}
await caption("⑥ 站点详情：24 小时画像、会员占比与热门目的地");
await hold(2600);

// ⑦ heatmap click
await caption("⑦ 时间热力图：点击周一 8 点格子，反查全局时段");
await clickEl(page.getByRole("button", { name: /返回城市概览/ }));
await page.waitForTimeout(900);
await clickEl(page.locator(".heat-svg rect").nth(8));
await hold(2000);

// ⑧ scatter
await caption("⑧ 站点画像：会员依赖 × 接驳距离，点击联动详情");
await clickEl(page.getByRole("button", { name: /站点画像/ }));
await page.waitForTimeout(800);
const circles = page.locator(".scatter-svg circle");
const n = await circles.count();
if (n > 10) await clickEl(circles.nth(Math.floor(n * 0.7)));
await hold(2000);

// ⑨ OD corridors
await caption("⑨ OD 走廊：热门起点—终点，点击定位起点");
await clickEl(page.getByRole("button", { name: /返回城市概览/ })).catch(() => {});
await clickEl(page.getByRole("button", { name: /OD 走廊/ }));
await page.waitForTimeout(700);
await clickEl(page.locator(".flow-row").first());
await hold(2200);

// ⑩ demo mode
await caption("⑩ 演示模式：五步自动脚本，适合答辩与录屏");
await clickEl(page.getByRole("button", { name: /演示模式/ }));
await hold(7000);
await clickEl(page.getByRole("button", { name: /退出演示/ })).catch(() => {});
await page.waitForTimeout(800);

// ⑪ lab
await caption("⑪ 组件测试台：独立组件、受控参数、事件日志、FPS");
await clickEl(page.locator('a[href="#/lab"]'));
await hold(2500);
await hold(1800);
await clickEl(page.getByRole("button", { name: "2023", exact: true }));
await page.waitForTimeout(800);
await page.mouse.move(720, 500, { steps: 8 });
await page.mouse.wheel(0, 520);
await hold(1600);

// ⑫ empty data
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(400);
await caption("⑫ 空数据边界：组件显示空状态，不崩溃");
await clickEl(page.getByRole("button", { name: /模拟空数据/ }));
await hold(1800);
await clickEl(page.getByRole("button", { name: /恢复数据/ }));
await page.waitForTimeout(600);

// ⑬ back
await caption("⑬ 回到主应用：完整功能演示结束");
await clickEl(page.getByRole("button", { name: /返回主应用/ }));
await page.waitForTimeout(1600);
await hold(2200);

copyCard("outro", 12);
console.log("total frames", i);
await browser.close();

