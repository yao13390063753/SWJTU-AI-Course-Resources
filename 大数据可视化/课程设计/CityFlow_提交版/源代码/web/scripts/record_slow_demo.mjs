import { chromium } from "playwright-core";
import fs from "fs";

const root = "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow";
const frames = `${root}\\assets\\video_frames_slow`;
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
    #video-subtitle{position:fixed;z-index:99998;top:70px;left:50%;transform:translateX(-50%);
      width:min(760px,70vw);background:rgba(8,14,27,.95);border:1px solid #2a4664;
      border-left:3px solid #22d3ee;color:#e8eef9;padding:9px 14px 10px;border-radius:8px;
      pointer-events:none;box-shadow:0 12px 34px rgba(0,0,0,.5)}
    #video-subtitle .t{font-size:10.5px;letter-spacing:1.2px;color:#67e8f9;font-weight:700;margin-bottom:3px}
    #video-subtitle .b{font-size:14px;line-height:1.5;color:#e8eef9}
  `;
  document.head.appendChild(style);
  const c = document.createElement("div");
  c.id = "demo-cursor";
  document.body.appendChild(c);
  const sub = document.createElement("div");
  sub.id = "video-subtitle";
  sub.innerHTML = '<div class="t"></div><div class="b"></div>';
  document.body.appendChild(sub);
  window.__setSubtitle = (t, b) => {
    sub.querySelector(".t").textContent = t;
    sub.querySelector(".b").textContent = b;
  };
  document.addEventListener("mousemove", (e) => {
    c.style.left = e.clientX + "px";
    c.style.top = e.clientY + "px";
  });
});
await page.mouse.move(760, 430, { steps: 8 });

async function snap() {
  await page.screenshot({ path: `${frames}/frame_${String(i).padStart(4, "0")}.png` });
  i++;
  if (i % 100 === 0) console.log("frames", i);
}
async function hold(ms) {
  const end = Date.now() + ms;
  while (Date.now() < end) {
    await snap();
    await page.waitForTimeout(80);
  }
}
async function subtitle(title, text) {
  await page.evaluate(([t, b]) => window.__setSubtitle(t, b), [title, text]);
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
  await page.waitForTimeout(450);
}

// ① overview
await subtitle(
  "① 城市总览 · 2019.05",
  "2019 年 5 月，Citi Bike 共记录 192 万次骑行。六边形越亮，起终点越密集；曼哈顿中城与下城是核心，布鲁克林西北部形成第二条带。"
);
await hold(15000);

// ② 2023
await subtitle(
  "② 年际对比 · 2023.05",
  "切到 2023 年 5 月：骑行量 345 万次，比 2019 年同期增长 79.4%。活跃站点从 794 个增至 1,823 个，网络明显扩张。"
);
await clickEl(page.getByRole("button", { name: "2023", exact: true }));
await hold(13000);

// ③ users
await subtitle(
  "③ 用户类型：会员 / 单次",
  "会员占比从 84.8% 降到 80.5%，单次用户增长更快。会员曲线保持通勤双峰，单次用户更平缓、午后更高。"
);
await clickEl(page.getByRole("button", { name: "会员", exact: true }));
await hold(6000);
await clickEl(page.getByRole("button", { name: "单次", exact: true }));
await hold(6000);
await clickEl(page.getByRole("button", { name: "全部用户", exact: true }));
await hold(3000);

// ④ periods
await subtitle(
  "④ 时间节律：早高峰 / 晚高峰 / 夜间",
  "早高峰 7–10 点、晚高峰 16–20 点形成双峰；晚高峰约占全天三分之一，是最需要调度与运力的窗口。"
);
await clickEl(page.getByRole("button", { name: "早高峰", exact: true }));
await hold(7000);
await clickEl(page.getByRole("button", { name: "晚高峰", exact: true }));
await hold(8000);
await clickEl(page.getByRole("button", { name: "夜间", exact: true }));
await hold(6500);
await clickEl(page.getByRole("button", { name: "全天", exact: true }));
await hold(2000);

// ⑤ color + LOD
await subtitle(
  "⑤ 空间配色与可视可扩展性",
  "站点颜色可以按行政区切换，也可以按功能聚类。地图低缩放看 700 米六边形，高缩放切到 350 米，10.8 级后显示 1,887 个站点。"
);
await clickEl(page.getByRole("button", { name: "按行政区", exact: true }));
await hold(6000);
await clickEl(page.getByRole("button", { name: "按功能聚类", exact: true }));
await hold(4000);

// ⑥ station detail
await subtitle(
  "⑥ 站点详情：最繁忙站点",
  "点击最繁忙站点 West St & Chambers St，地图飞行到 13 级。右侧给出 KPI、2019/2023 两条 24 小时曲线和 Top 5 目的地。"
);
await clickEl(page.locator(".top-row").first());
await hold(22000);

// ⑦ map click
await subtitle(
  "⑦ 地图点击：任意站点联动",
  "在地图上点另一个站点，详情同步更新。Warren St & W Broadway 是 2023 年新增站点，所以 2019 年曲线为空，这是数据边界的一个例子。"
);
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
  return { x: r.left + p.x, y: r.top + p.y };
});
if (pt) {
  await page.mouse.move(pt.x, pt.y, { steps: 12 });
  await page.waitForTimeout(900);
  await hold(2500);
  await page.mouse.click(pt.x, pt.y);
  await hold(15000);
}

// ⑧ heatmap
await subtitle(
  "⑧ 时间热力图：反查全局时段",
  "点击小时 × 星期热力格，可以把全局时段切到周一 8 点；地图、散点、详情会一起更新，用来验证时间模式。"
);
await clickEl(page.getByRole("button", { name: /返回城市概览/ }));
await page.waitForTimeout(700);
await clickEl(page.locator(".heat-svg rect").nth(8));
await hold(12000);

// ⑨ scatter
await subtitle(
  "⑨ 站点画像：会员依赖 × 接驳距离",
  "散点横轴是会员骑行占比，纵轴是到最近地铁入口的距离；点大小是端点量，颜色是功能分型。点击任意点可以联动详情。"
);
await clickEl(page.getByRole("button", { name: /站点画像/ }));
await page.waitForTimeout(700);
const circles = page.locator(".scatter-svg circle");
const n = await circles.count();
if (n > 10) await clickEl(circles.nth(Math.floor(n * 0.7)));
await hold(15000);

// ⑩ OD
await subtitle(
  "⑩ OD 走廊：热门起点—终点",
  "OD 列表按骑行量排序，地图上的弧线表示方向。选中站点后只保留相关弧线；2023 年头部走廊集中在 Hudson Square / Tribeca。"
);
await clickEl(page.getByRole("button", { name: /返回城市概览/ })).catch(() => {});
await clickEl(page.getByRole("button", { name: /OD 走廊/ }));
await page.waitForTimeout(600);
await clickEl(page.locator(".flow-row").first());
await hold(15000);

// ⑪ demo
await subtitle(
  "⑪ 演示模式：五步自动脚本",
  "演示模式把总量、早高峰、接驳、2023、单次用户串成五步自动脚本；答辩或录屏时不需要手动找按钮。"
);
await clickEl(page.getByRole("button", { name: /演示模式/ }));
await hold(16000);
await clickEl(page.getByRole("button", { name: /退出演示/ })).catch(() => {});
await hold(2000);

// ⑫ lab
await subtitle(
  "⑫ 组件测试台：可独立运行、可回归",
  "测试台独立挂载 MapView、时间热力图、散点与 OD；右侧记录每次回调，FPS 面板显示帧率。模拟空数据可以验证边界情况。"
);
await clickEl(page.locator('a[href="#/lab"]'));
await hold(15000);
await clickEl(page.getByRole("button", { name: "2023", exact: true }));
await hold(6000);
await page.mouse.move(720, 500, { steps: 8 });
await page.mouse.wheel(0, 520);
await hold(8000);
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(500);
await clickEl(page.getByRole("button", { name: /模拟空数据/ }));
await hold(10000);
await clickEl(page.getByRole("button", { name: /恢复数据/ }));
await hold(2000);

// ⑬ summary
await subtitle(
  "⑬ 总结：从数据管线到联动视图",
  "离线管线把 2,396 万条原始行程压缩到约 2.7 MB；前端用六边形、热力图、散点、OD 与详情五个视图完成联动分析。"
);
await clickEl(page.getByRole("button", { name: /返回主应用/ }));
await hold(8000);

copyCard("outro", 12);
console.log("total frames", i);
await browser.close();
