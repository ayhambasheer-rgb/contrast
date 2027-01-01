#!/usr/bin/env node
// Generates the site's design tokens from the Flutter source of truth
// (lib/src/tokens/*.dart), so the website can never drift from the package:
//
//   app/contrast-tokens.css   CSS custom properties (light + dark roles,
//                             palette, type scale, space, radius, size,
//                             stroke, motion, opacity, elevation)
//   lib/generated/tokens.json the same values for the foundations pages
//
//   node scripts/tokens.mjs
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, "../..");
const tokDir = path.join(repo, "lib/src/tokens");
const cssOut = path.join(here, "../app/contrast-tokens.css");
const jsonOut = path.join(here, "../lib/generated/tokens.json");

if (!fs.existsSync(tokDir)) {
  console.log("tokens: ../lib not found, keeping the committed token files");
  process.exit(0);
}

const read = (f) => fs.readFileSync(path.join(tokDir, f), "utf8");
const kebab = (s) => s.replace(/([a-z0-9])([A-Z])/g, "$1-$2").replace(/([a-z])([0-9])/g, "$1-$2").toLowerCase();

/** Body of `abstract final class Name { ... }` or a const constructor call. */
function block(src, startRe) {
  const m = src.match(startRe);
  if (!m) throw new Error(`tokens: block not found: ${startRe}`);
  let i = m.index + m[0].length - 1;
  const open = src[i];
  const close = open === "{" ? "}" : ")";
  let depth = 0;
  for (let j = i; j < src.length; j++) {
    if (src[j] === open) depth++;
    else if (src[j] === close && --depth === 0) return src.slice(i + 1, j);
  }
  throw new Error("tokens: unbalanced block");
}

/** `/// doc` + `static const double name = value;` pairs. */
function doubles(body) {
  const out = [];
  for (const m of body.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*static const double (\w+) = ([\w.]+);/g)) {
    const doc = m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").trim();
    out.push({ name: m[2], raw: m[3], doc });
  }
  const byName = Object.fromEntries(out.map((t) => [t.name, t]));
  for (const t of out) {
    let v = t.raw;
    while (isNaN(Number(v)) && byName[v]) v = byName[v].raw;
    t.value = Number(v);
    t.alias = isNaN(Number(t.raw)) ? t.raw : undefined;
  }
  return out;
}

const hex = (argb) => {
  const a = parseInt(argb.slice(0, 2), 16) / 255;
  const rgb = "#" + argb.slice(2).toUpperCase();
  return { hex: rgb, alpha: Math.round(a * 100) / 100 };
};

// ── Colours ──
const colorsSrc = read("colors.dart");
const paletteBody = block(colorsSrc, /abstract final class ContrastPalette \{/);
const palette = [];
for (const m of paletteBody.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*static const Color (\w+) = Color\(0x([0-9A-Fa-f]{8})\);/g)) {
  palette.push({
    name: m[2],
    ...hex(m[3]),
    doc: m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").trim(),
  });
}
const pal = Object.fromEntries(palette.map((p) => [p.name, p]));

const roleDocs = {};
const classBody = block(colorsSrc, /^class ContrastColors \{/m);
for (const m of classBody.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*final Color (\w+);/g)) {
  roleDocs[m[2]] = m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").replace(/\[(\w+)\]/g, "$1").trim();
}
function roles(which) {
  const body = block(colorsSrc, new RegExp(`static const ContrastColors ${which} = ContrastColors\\(`));
  const out = {};
  for (const m of body.matchAll(/(\w+): (ContrastPalette\.(\w+)|Color\(0x([0-9A-Fa-f]{8})\))/g)) {
    out[m[1]] = m[3] ? { ...pal[m[3]], palette: m[3] } : { ...hex(m[4]) };
  }
  return out;
}
const light = roles("light");
const dark = roles("dark");

const pairs = [];
for (const m of classBody.matchAll(/ContrastPair\(\s*'([^']+)',\s*(\w+),\s*(\w+),\s*([\d.]+),?\s*\)/g)) {
  pairs.push({ name: m[1], fg: m[2], bg: m[3], min: Number(m[4]) });
}

// ── Typography ──
const typeSrc = read("typography.dart");
const weights = {};
for (const m of block(typeSrc, /abstract final class ContrastWeight \{/).matchAll(/static const FontWeight (\w+) = FontWeight\.w(\d+);/g)) weights[m[1]] = Number(m[2]);
const leading = Object.fromEntries(doubles(block(typeSrc, /abstract final class ContrastLeading \{/)).map((t) => [t.name, t.value]));
const typeDocs = {};
for (const m of typeSrc.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*final TextStyle (\w+);/g)) {
  typeDocs[m[2]] = m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").trim();
}
const type = [];
for (const m of typeSrc.matchAll(/(\w+): s\((\d+), (\d+), ContrastWeight\.(\w+)\)/g)) {
  type.push({
    name: m[1],
    size: Number(m[2]),
    weight: weights[m[4]],
    lineHeight: Math.round((Number(m[3]) / Number(m[2])) * 10000) / 10000,
    letterSpacing: 0,
    doc: (typeDocs[m[1]] ?? "").replace(/^\d+ \/ \w+ — /, ""),
  });
}

// ── Scales ──
const space = doubles(block(read("spacing.dart"), /abstract final class ContrastSpace \{/));
const radius = doubles(block(read("radius.dart"), /abstract final class ContrastRadius \{/));
const size = doubles(block(read("size.dart"), /abstract final class ContrastSize \{/));
const stroke = doubles(block(read("stroke.dart"), /abstract final class ContrastStroke \{/));
const opacity = doubles(block(read("opacity.dart"), /abstract final class ContrastOpacity \{/));
const elevation = doubles(block(read("elevation.dart"), /abstract final class ContrastElevation \{/));

const motionSrc = read("motion.dart");
const motion = [];
for (const m of motionSrc.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*static const Duration (\w+) = (?:Duration\((milliseconds|seconds): (\d+)\)|Duration\.zero);/g)) {
  const ms = m[3] === "seconds" ? Number(m[4]) * 1000 : m[3] ? Number(m[4]) : 0;
  motion.push({ name: m[2], ms, doc: m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").trim() });
}
const curves = [];
for (const m of motionSrc.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*static const Curve (\w+) = Cubic\(([^)]+)\);/g)) {
  curves.push({ name: m[2], flutter: `Cubic(${m[3]})`, css: `cubic-bezier(${m[3]})`, doc: m[1].replace(/^\s*\/\/\/ ?/gm, "").replace(/\s*\n\s*/g, " ").trim() });
}
// The spring, critically damped (no bounce), sampled into a linear() easing:
// x(t) = 1 - (1 + wt) e^(-wt), with w = 2 pi / duration. CSS needs an end, so
// it runs until 0.2% is left (4/3 of the spring's own duration).
const springMs = Number(motionSrc.match(/withDurationAndBounce\(\s*duration: const Duration\(milliseconds: (\d+)\)/)[1]);
const springRun = Math.round((springMs * 4) / 3);
const springAt = (t) => 1 - (1 + (2 * Math.PI * t) / springMs) * Math.exp((-2 * Math.PI * t) / springMs);
const springStops = Array.from({ length: 21 }, (_, i) => (i === 20 ? 1 : Number(springAt((springRun * i) / 20).toFixed(4))));
curves.push({ name: "spring", flutter: `${springMs}ms, no bounce`, css: `linear(${springStops.join(", ")})`, doc: "For marks that slide between places: the navigation pill, a segment, a slide let go of." });

// ── Shadow (from floatingShadow) ──
const sh = read("elevation.dart").match(/blurRadius: (\d+),\s*offset: const Offset\((\d+), (\d+)\)/);
const shadow = { blur: Number(sh[1]), x: Number(sh[2]), y: Number(sh[3]) };

// ── CSS ──
const px = (n) => (n >= 999 ? "9999px" : `${n}px`);
const colorCss = (c) => (c.alpha === 1 ? c.hex : `rgb(0 0 0 / ${Math.round(c.alpha * 100)}%)`);
const L = [];
L.push("/* Generated by scripts/tokens.mjs from lib/src/tokens/*.dart. Do not edit. */");
L.push("");
L.push("/* Tailwind theme: the default hue palette is removed so no utility can");
L.push("   produce a hue; every colour utility resolves to a Contrast role. */");
L.push("@theme {");
L.push("  --color-*: initial;");
L.push("  --color-white: #FFFFFF;");
L.push("  --color-black: #000000;");
L.push("  --color-transparent: transparent;");
L.push("  --color-current: currentColor;");
L.push("  /* Space (ContrastSpace) */");
for (const t of space) L.push(`  --spacing-${kebab(t.name)}: ${px(t.value)};`);
L.push("  /* Radius (ContrastRadius) */");
for (const t of radius) L.push(`  --radius-${kebab(t.name)}: ${px(t.value)};`);
L.push("  /* Type scale (ContrastTypography) */");
for (const w of Object.entries(weights)) L.push(`  --font-weight-${w[0]}: ${w[1]};`);
for (const l of Object.entries(leading)) L.push(`  --leading-${l[0]}: ${l[1]};`);
for (const t of type) {
  const k = kebab(t.name);
  L.push(`  --text-${k}: ${t.size}px;`);
  L.push(`  --text-${k}--line-height: ${t.lineHeight};`);
  L.push(`  --text-${k}--font-weight: ${t.weight};`);
  if (t.letterSpacing) L.push(`  --text-${k}--letter-spacing: ${t.letterSpacing}px;`);
}
L.push("  /* Easing (ContrastMotion) */");
for (const c of curves) L.push(`  --ease-${kebab(c.name)}: ${c.css};`);
L.push("  --shadow-floating: var(--shadow-floating-value);");
L.push("}");
L.push("");
L.push("@theme inline {");
for (const k of Object.keys(light)) L.push(`  --color-${kebab(k)}: var(--${kebab(k)});`);
L.push("}");
L.push("");
L.push(":root {");
L.push("  /* Palette (raw values: components read the roles) */");
for (const p of palette) L.push(`  --palette-${kebab(p.name)}: ${p.hex};`);
L.push("  /* Size (ContrastSize) */");
for (const t of size) L.push(`  --size-${kebab(t.name)}: ${px(t.value)};`);
L.push("  /* Stroke (ContrastStroke) */");
for (const t of stroke) L.push(`  --stroke-${kebab(t.name)}: ${px(t.value)};`);
L.push("  /* Opacity (ContrastOpacity) */");
for (const t of opacity) L.push(`  --opacity-${kebab(t.name)}: ${t.value};`);
L.push("  /* Motion (ContrastMotion) */");
for (const t of motion) L.push(`  --motion-${kebab(t.name)}: ${t.ms}ms;`);
L.push(`  --motion-spring: ${springRun}ms;`);
L.push("}");
L.push("");
const roleBlock = (sel, set, isDark) => {
  L.push(`${sel} {`);
  L.push(`  color-scheme: ${isDark ? "dark" : "light"};`);
  for (const [k, v] of Object.entries(set)) L.push(`  --${kebab(k)}: ${colorCss(v)};`);
  L.push(
    isDark
      ? "  --shadow-floating-value: 0 0 #0000;\n  --border-floating: var(--border-subtle);"
      : `  --shadow-floating-value: ${shadow.x}px ${shadow.y}px ${shadow.blur}px ${colorCss(set.shadow)};\n  --border-floating: transparent;`,
  );
  L.push("}");
};
roleBlock(":root,\n.light", light, false);
L.push("");
roleBlock(".dark", dark, true);
L.push("");
L.push("/* Reduce motion collapses every duration to instant, as ContrastMotion.of does. */");
L.push("@media (prefers-reduced-motion: reduce) {");
L.push("  :root {");
for (const t of motion) L.push(`    --motion-${kebab(t.name)}: 0ms;`);
L.push("    --motion-spring: 0ms;");
L.push("  }");
L.push("}");
fs.writeFileSync(cssOut, L.join("\n") + "\n");

fs.mkdirSync(path.dirname(jsonOut), { recursive: true });
fs.writeFileSync(
  jsonOut,
  JSON.stringify(
    { palette, roles: { light, dark }, roleDocs, pairs, weights, leading, type, space, radius, size, stroke, opacity, elevation, motion, curves, springRun, shadow },
    null,
    1,
  ) + "\n",
);
// Contrast Studio reads the same values, without Flutter (lib/src/studio).
const studioOut = path.resolve(here, "../../lib/src/studio/data/tokens.json");
if (fs.existsSync(path.dirname(studioOut))) fs.copyFileSync(jsonOut, studioOut);
console.log(`tokens: ${palette.length} palette, ${Object.keys(light).length} roles, ${type.length} type roles -> app/contrast-tokens.css`);
