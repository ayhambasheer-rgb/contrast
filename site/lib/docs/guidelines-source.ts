import fs from "node:fs";
import path from "node:path";

/** GUIDELINES.md (copied into content/ by scripts/docs.mjs). The artifact build swaps this module for a bundled copy. */
export function guidelinesMarkdown() {
  return fs.readFileSync(path.join(process.cwd(), "content/GUIDELINES.md"), "utf8");
}

/** Whether the Flutter gallery build is present. */
export function flutterBuilt() {
  return fs.existsSync(path.join(process.cwd(), "public/flutter/index.html"));
}
