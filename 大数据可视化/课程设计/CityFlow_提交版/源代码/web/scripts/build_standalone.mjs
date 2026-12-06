import { build } from "esbuild";
import fs from "fs";

const outDir = "C:\\Users\\18705\\Documents\\deepseek-harness\\default-workspace\\cityflow\\standalone";
fs.mkdirSync(outDir, { recursive: true });

await build({
  entryPoints: ["src/standalone.tsx"],
  bundle: true,
  format: "iife",
  minify: true,
  platform: "browser",
  target: ["es2020"],
  jsx: "automatic",
  define: {
    "process.env.NODE_ENV": '"production"',
  },
  outfile: `${outDir}\\app.js`,
  logLevel: "info",
});

console.log("standalone app.js written");
