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
await page.addInitScript(() => {
  const Native = window.Worker;
  window.Worker = function (url, opts) {
    const w = new Native(url, opts);
    const post = w.postMessage.bind(w);
    w.postMessage = function (msg, transfer) {
      console.log("TO_WORKER", JSON.stringify(msg).slice(0, 240));
      return post(msg, transfer);
    };
    w.addEventListener("message", (e) => {
      console.log("FROM_WORKER", JSON.stringify(e.data).slice(0, 240));
    });
    w.addEventListener("error", (e) => {
      console.log("WORKER_ERR", e.message, e.filename, e.lineno, e.colno);
    });
    return w;
  };
});
await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(5000);
await browser.close();
