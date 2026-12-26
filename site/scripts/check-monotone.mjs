#!/usr/bin/env node
// Fails if any hue appears in the site's sources or built CSS: Contrast is
// black, white and neutral greys only. Checks hex, rgb(), hsl(), oklch()/
// oklab()/lch()/lab() literals and Tailwind hue palette classes.
//
//   node scripts/check-monotone.mjs        (also runs as part of `npm run check`)
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const dirs = ["app", "components", "lib", "artifact"].map((d) => path.join(root, d));
const built = path.join(root, ".next/static");
const exts = new Set([".ts", ".tsx", ".css", ".mjs", ".js", ".json"]);

function walk(dir, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p, out);
    else if (exts.has(path.extname(e.name))) out.push(p);
  }
  return out;
}

const problems = [];
const near = (a, b, c, tol) => Math.max(a, b, c) - Math.min(a, b, c) <= tol;
const HUES = "red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose|slate|gray|zinc|stone";

function check(file, text, css) {
  const rel = path.relative(root, file);
  const report = (m, why) => problems.push(`${rel}: ${m} (${why})`);
  for (const m of text.matchAll(/#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})\b/g)) {
    let h = m[1];
    if (!css && /^\d{4}$/.test(h)) continue; // order numbers in copy (#1042), not colours
    if (h.length <= 4) h = [...h].map((c) => c + c).join("");
    const [r, g, b] = [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16));
    // Only treat it as a colour where it can be one (skip ids like #1042 in copy).
    const ctx = text.slice(Math.max(0, m.index - 40), m.index);
    if (!css && h.length === 8 && /^#\d{4}$/.test(m[0])) continue;
    if (!css && !/(color|background|fill|stroke|border|shadow|#|:|=|\(|,)\s*["'`]?$/i.test(ctx)) continue;
    if (!near(r, g, b, 0)) report(m[0], "non-grey hex");
  }
  for (const m of text.matchAll(/rgba?\(\s*(\d+)[\s,]+(\d+)[\s,]+(\d+)/g)) if (!near(+m[1], +m[2], +m[3], 0)) report(m[0], "non-grey rgb");
  for (const m of text.matchAll(/hsla?\(\s*[\d.]+(?:deg)?[\s,]+([\d.]+)%/g)) if (+m[1] > 0) report(m[0], "saturated hsl");
  for (const m of text.matchAll(/(?:ok)?lch\(\s*[\d.%]+\s+([\d.]+)/g)) if (+m[1] > 0.0001) report(m[0], "chroma > 0");
  for (const m of text.matchAll(/(?:ok)?lab\(\s*[\d.%]+\s+(-?[\d.]+)\s+(-?[\d.]+)/g)) if (Math.abs(+m[1]) > 0.0001 || Math.abs(+m[2]) > 0.0001) report(m[0], "chroma > 0");
  if (!css) for (const m of text.matchAll(new RegExp(String.raw`\b(?:bg|text|border|ring|fill|stroke|from|to|via|outline|shadow|accent|caret|decoration)-(?:${HUES})-\d{2,3}\b`, "g"))) report(m[0], "Tailwind hue class");
}

for (const f of dirs.flatMap((d) => walk(d))) check(f, fs.readFileSync(f, "utf8"), f.endsWith(".css"));
const cssFiles = [...walk(built), ...walk(path.join(root, "out-artifact")).filter((f) => !f.includes("/flutter/"))].filter((f) => f.endsWith(".css"));
for (const f of cssFiles) check(f, fs.readFileSync(f, "utf8"), true);

if (problems.length) {
  console.error(`check-monotone: ${problems.length} hue(s) found\n` + problems.map((p) => "  " + p).join("\n"));
  process.exit(1);
}
console.log(`check-monotone: no hue in ${dirs.flatMap((d) => walk(d)).length} source files and ${cssFiles.length} built CSS files`);
