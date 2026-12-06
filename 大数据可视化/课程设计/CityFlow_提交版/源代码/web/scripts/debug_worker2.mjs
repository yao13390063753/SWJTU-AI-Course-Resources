import { chromium } from "playwright-core";

const file = "file:///C:/Users/18705/Documents/deepseek-harness/default-workspace/cityflow/standalone/index.htm";
const browser = await chromium.launch({
  executablePath: "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  headless: true,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
page.on("console", (m) => console.log("CONSOLE", m.type(), m.text()));
await page.goto(file, { waitUntil: "load", timeout: 60000 });
await page.waitForTimeout(2500);

const result = await page.evaluate(async () => {
  const base = document.getElementById("maplibre-worker-src").textContent;
  const results = [];
  async function test(name, src, type) {
    return new Promise((resolve) => {
      const msgs = [];
      let err = null;
      try {
        const url = URL.createObjectURL(new Blob([src], { type: "text/javascript" }));
        const w = type ? new Worker(url, { type }) : new Worker(url);
        w.onmessage = (e) => msgs.push(e.data);
        w.onerror = (e) => {
          err = { message: e.message, filename: e.filename, lineno: e.lineno, colno: e.colno };
        };
        setTimeout(() => {
          try { w.terminate(); } catch {}
          resolve({ name, msgs, err });
        }, 1500);
      } catch (e) {
        resolve({ name, msgs, err: String(e) });
      }
    });
  }
  results.push(await test("simple-classic", 'self.postMessage("simple-ok")', "classic"));
  results.push(await test("simple-module", 'self.postMessage("module-ok")', "module"));
  results.push(await test("worker-classic", base + '\nself.postMessage("worker-classic-ok")', "classic"));
  results.push(await test("worker-module", base + '\nself.postMessage("worker-module-ok")', "module"));
  return results;
});
console.log(JSON.stringify(result, null, 2));
await browser.close();
