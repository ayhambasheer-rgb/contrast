#!/usr/bin/env node
// Copies docs/GUIDELINES.md into site/content/ so the Guidelines pages build
// even where only site/ is deployed.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const src = path.resolve(here, "../../docs/GUIDELINES.md");
const out = path.join(here, "../content/GUIDELINES.md");
if (!fs.existsSync(src)) {
  console.log("docs: ../docs not found, keeping the committed copy");
  process.exit(0);
}
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.copyFileSync(src, out);
console.log("docs: GUIDELINES.md -> content/GUIDELINES.md");
