#!/usr/bin/env node
// After `vite build`: writes out-artifact/index.html (classic deferred script,
// relative paths, no inline script) and copies the trimmed Flutter gallery
// with relative CanvasKit / font-fallback paths and no <base href>.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const site = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const out = path.join(site, "out-artifact");

const favicon =
  "data:image/svg+xml," +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" fill="none" stroke="#000" stroke-width="2.4"/><path d="M12 2a10 10 0 0 0 0 20z"/></svg>',
  );

fs.writeFileSync(
  path.join(out, "index.html"),
  `<!DOCTYPE html>
<html lang="en" dir="ltr" class="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Contrast · Design system</title>
<meta name="claude:search" content="Documentation website for Contrast, a monotone black-and-white Flutter design system. Browse foundations, 64 live components with Flutter code, phone-frame screen patterns and guidelines, with light/dark and right-to-left toggles.">
<meta name="description" content="Contrast is a monotone baseline design system for Flutter: black, white and a neutral grey ramp.">
<link rel="icon" href="${favicon}">
<link rel="stylesheet" href="app.css">
<script defer src="app.js"></script>
</head>
<body class="min-h-dvh">
<div id="root"></div>
<noscript>Contrast needs JavaScript to show its live components.</noscript>
</body>
</html>
`,
);

const src = path.join(site, "public/flutter");
const dst = path.join(out, "flutter");
fs.rmSync(dst, { recursive: true, force: true });
fs.cpSync(src, dst, { recursive: true });
// Relative everything: the artifact is not served at a domain root.
const idx = path.join(dst, "index.html");
fs.writeFileSync(
  idx,
  fs
    .readFileSync(idx, "utf8")
    .replace(/<!--[\s\S]*?-->/g, "")
    .replace(/<base href="[^"]*">\s*/g, "")
    .replace(/<link rel="manifest"[^>]*>\s*/g, "")
    .replace(/<link rel="apple-touch-icon"[^>]*>\s*/g, "")
    .replace(/\n\s*\n+/g, "\n"),
);
const boot = path.join(dst, "flutter_bootstrap.js");
fs.writeFileSync(
  boot,
  fs
    .readFileSync(boot, "utf8")
    .replace(/canvasKitBaseUrl:"[^"]*"/, 'canvasKitBaseUrl:"canvaskit/"')
    .replace(/fontFallbackBaseUrl:"[^"]*"/, 'fontFallbackBaseUrl:"assets/fonts/fallback/"'),
);
fs.rmSync(path.join(dst, "manifest.json"), { force: true });
fs.rmSync(path.join(dst, "icons"), { recursive: true, force: true });

const files = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? files(path.join(d, e.name)) : [path.join(d, e.name)]));
const all = files(out);
const outside = all.filter((f) => !f.startsWith(dst + path.sep));
const size = (fs_) => fs_.reduce((n, f) => n + fs.statSync(f).size, 0);
console.log(`artifact: ${all.length} files, ${(size(all) / 1e6).toFixed(1)} MB; outside flutter/: ${outside.length} files, ${(size(outside) / 1e6).toFixed(2)} MB`);
console.log(outside.map((f) => "  " + path.relative(out, f)).join("\n"));
