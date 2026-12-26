#!/usr/bin/env node
// Extracts the public API of every Contrast component from the Dart sources
// (lib/src/components/*.dart): class docs, constructor parameters with their
// types, defaults and field docs, static `show`/`confirm` entry points and
// enums. Writes site/lib/generated/api.json, which the component pages use
// for their props tables, descriptions and anatomy.
//
//   node scripts/api.mjs
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, "../..");
const srcDir = path.join(repo, "lib/src/components");
const outFile = path.join(here, "../lib/generated/api.json");

if (!fs.existsSync(srcDir)) {
  console.log("api: ../lib not found, keeping the committed api.json");
  process.exit(0);
}

/** Index of the brace that closes the one at `open`. */
function matchBrace(s, open, o = "{", c = "}") {
  let depth = 0;
  let str = null;
  for (let i = open; i < s.length; i++) {
    const ch = s[i];
    if (str) {
      if (ch === "\\") i++;
      else if (ch === str) str = null;
      continue;
    }
    if (ch === "'" || ch === '"') str = ch;
    else if (ch === "/" && s[i + 1] === "/") i = s.indexOf("\n", i);
    else if (ch === o) depth++;
    else if (ch === c && --depth === 0) return i;
  }
  return -1;
}

function splitTop(s) {
  const out = [];
  let depth = 0;
  let cur = "";
  for (const ch of s) {
    if ("([{<".includes(ch)) depth++;
    if (")]}>".includes(ch)) depth--;
    if (ch === "," && depth === 0) {
      out.push(cur);
      cur = "";
    } else cur += ch;
  }
  if (cur.trim()) out.push(cur);
  return out.map((x) => x.replace(/\/\/[^\n]*/g, "").trim()).filter(Boolean);
}

function cleanDoc(lines) {
  return lines
    .map((l) => l.replace(/^\s*\/\/\/ ?/, ""))
    .join("\n")
    .replace(/\[([A-Za-z_.]+)\]/g, "`$1`")
    .trim();
}

/** Doc comment lines directly above position `idx`. */
function docAbove(s, idx) {
  const before = s.slice(0, idx).split("\n");
  before.pop();
  const lines = [];
  while (before.length) {
    const l = before[before.length - 1];
    if (/^\s*\/\/\//.test(l)) lines.unshift(before.pop());
    else if (/^\s*@/.test(l)) before.pop();
    else break;
  }
  return cleanDoc(lines);
}

function sections(doc) {
  const paras = doc
    .split(/\n\s*\n/)
    .map((p) => (/^\s*\* /m.test(p) ? p.trim() : p.replace(/\s*\n\s*/g, " ").trim()));
  const find = (re) => paras.find((p) => re.test(p));
  const out = { summary: paras[0] };
  const use = find(/^Use for:/);
  if (use) {
    const [u, d] = use.split(/\s*Don't use for:\s*/);
    out.useFor = u.replace(/^Use for:\s*/, "");
    if (d) out.dontUseFor = d;
  }
  const anatomy = find(/^Anatomy:/);
  if (anatomy) {
    const [a, st] = anatomy.split(/\s*States:\s*/);
    out.anatomy = a.replace(/^Anatomy:\s*/, "");
    if (st) out.states = st;
  }
  const states = find(/^States:/);
  if (states) out.states = states.replace(/^States:\s*/, "");
  const tokens = find(/^Tokens:/);
  if (tokens) out.tokens = tokens.replace(/^Tokens:\s*/, "");
  const rest = paras.slice(1).filter((p) => ![use, anatomy, states, tokens].includes(p));
  if (rest.length) out.notes = rest;
  return out;
}

function parseParams(list, fields, cls) {
  const inner = list.trim().replace(/^\{|\}$/g, "");
  const named = list.includes("{");
  const parts = [];
  // positional before `{`, named inside.
  const brace = list.indexOf("{");
  const positional = brace >= 0 ? list.slice(0, brace) : list;
  const namedPart = brace >= 0 ? list.slice(brace + 1, list.lastIndexOf("}")) : "";
  for (const p of splitTop(positional)) parts.push({ raw: p, positional: true });
  for (const p of splitTop(namedPart)) parts.push({ raw: p, positional: false });
  void inner;
  void named;
  const out = [];
  for (const { raw, positional } of parts) {
    if (/^super\./.test(raw) || raw === "") continue;
    let m = raw.match(/^(required\s+)?(?:([\w<>?,\s.()]+?)\s+)?this\.(\w+)(?:\s*=\s*([^]*))?$/);
    let name, type, def, required;
    if (m) {
      required = !!m[1] || positional;
      name = m[3];
      def = m[4]?.trim();
      type = m[2]?.trim() || fields[name]?.type;
    } else {
      m = raw.match(/^(required\s+)?([^=]+?)\s+(\w+)(?:\s*=\s*([^]*))?$/);
      if (!m) continue;
      required = !!m[1] || positional;
      type = m[2].trim();
      name = m[3];
      def = m[4]?.trim();
    }
    if (name === "key" || name === "focusNode" && !fields[name]) continue;
    out.push({
      name,
      type: (type || "").replace(/\s+/g, " "),
      required,
      default: def ? def.replace(/\s+/g, " ") : undefined,
      doc: fields[name]?.doc ?? "",
    });
  }
  void cls;
  return out;
}

const api = {};

for (const file of fs.readdirSync(srcDir).sort()) {
  if (!file.endsWith(".dart")) continue;
  const s = fs.readFileSync(path.join(srcDir, file), "utf8");

  for (const m of s.matchAll(/^enum (\w+)\b[^{]*\{/gm)) {
    const name = m[1];
    const open = m.index + m[0].length - 1;
    const body = s.slice(open + 1, matchBrace(s, open));
    const values = [];
    for (const v of body.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*(\w+)\s*(?:\(|,|;|\n)/g)) {
      if (/^(const|final|static)$/.test(v[2])) continue;
      values.push({ name: v[2], doc: cleanDoc(v[1].trim().split("\n")).replace(/\n/g, " ") });
    }
    api[name] = { kind: "enum", file, doc: docAbove(s, m.index), values };
  }

  for (const m of s.matchAll(/^(?:abstract final )?class (Contrast\w+)\b[^{]*\{/gm)) {
    const name = m[1];
    const open = m.index + m[0].length - 1;
    const close = matchBrace(s, open);
    const body = s.slice(open + 1, close);
    const doc = docAbove(s, m.index);

    const fields = {};
    for (const f of body.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)+)[ \t]*final ([^;=]+?)\s+(\w+);/g)) {
      fields[f[3]] = { type: f[2].trim(), doc: cleanDoc(f[1].trim().split("\n")).replace(/\n/g, " ") };
    }

    const ctors = [];
    const ctorRe = new RegExp(
      `((?:[ \\t]*\\/\\/\\/[^\\n]*\\n)*)[ \\t]*(?:const |factory )?${name}(\\.\\w+)?\\(`,
      "g",
    );
    for (const c of body.matchAll(ctorRe)) {
      const start = c.index + c[0].length - 1;
      const end = matchBrace(body, start, "(", ")");
      const list = body.slice(start + 1, end);
      ctors.push({
        name: name + (c[2] ?? ""),
        doc: cleanDoc(c[1].trim().split("\n").filter(Boolean)).replace(/\n/g, " "),
        params: parseParams(list, fields, name),
      });
    }
    const statics = [];
    for (const st of body.matchAll(/((?:[ \t]*\/\/\/[^\n]*\n)*)[ \t]*static ([\w<>?]+(?:<[^>]*>)?) (\w+)(<\w+>)?\(/g)) {
      if (st[3].startsWith("_")) continue;
      const start = st.index + st[0].length - 1;
      const end = matchBrace(body, start, "(", ")");
      statics.push({
        name: `${name}.${st[3]}`,
        returns: st[2],
        doc: cleanDoc(st[1].trim().split("\n").filter(Boolean)).replace(/\n/g, " "),
        params: parseParams(body.slice(start + 1, end), fields, name).filter((p) => p.name !== "context"),
      });
    }
    api[name] = { kind: "class", file, doc, ...sections(doc), constructors: ctors, statics };
  }
}

fs.mkdirSync(path.dirname(outFile), { recursive: true });
fs.writeFileSync(outFile, JSON.stringify(api, null, 1) + "\n");
console.log(`api: ${Object.keys(api).length} classes/enums -> ${path.relative(process.cwd(), outFile)}`);
