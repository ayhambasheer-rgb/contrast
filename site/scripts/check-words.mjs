#!/usr/bin/env node
// The components' own words must be translatable: said with say("…") and
// present in arabic.ts. Catches English that only a screen reader would meet.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const dir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../components/contrast");
const arabic = fs.readFileSync(path.join(dir, "arabic.ts"), "utf8");
const known = new Set([...arabic.matchAll(/^ {2}("(?:[^"\\]|\\.)*"): /gm)].map((m) => JSON.parse(m[1])));
const problems = [];
for (const f of fs.readdirSync(dir).filter((f) => f.endsWith(".tsx"))) {
  const src = fs.readFileSync(path.join(dir, f), "utf8");
  const said = [...src.matchAll(/\bsay\(([^\n]*)/g)].flatMap((m) => [...m[1].split(/, \{|\)/)[0].matchAll(/"([^"]+)"/g)].map((w) => w[1]));
  const defaults = [...src.matchAll(/\b(?:\w*[lL]abel|hint|prompt) = "([^"]+)"/g)].map((m) => m[1]);
  const status = f === "icon.tsx" ? [...src.matchAll(/label: "([^"]+)", strong/g)].map((m) => m[1]) : [];
  for (const w of new Set([...said, ...defaults, ...status])) if (!known.has(w)) problems.push(`${f}: "${w}" has no Arabic in arabic.ts`);
  for (const m of src.matchAll(/\b(?:aria-label|aria-roledescription|semanticLabel|placeholder)=(?:"([^"]*[a-z][^"]*)"|\{`([^`]*)`\})/g)) {
    const text = (m[1] ?? m[2]).replace(/\$\{(?:[^{}]|\{[^{}]*\})*\}/g, "");
    if (/[A-Za-z]{2}/.test(text) && text !== "Contrast") problems.push(`${f}: ${m[0]} is fixed English; use say()`);
  }
  for (const m of src.matchAll(/className="sr-only">([^<{]*[A-Za-z]{2}[^<{]*)/g)) problems.push(`${f}: "${m[1].trim()}" is fixed English; use say()`);
}
if (problems.length) {
  console.error(problems.join("\n"));
  process.exit(1);
}
console.log(`check-words: ${known.size} phrases, all in Arabic`);
