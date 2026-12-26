import fs from "node:fs";
import path from "node:path";
import GithubSlugger from "github-slugger";

/** GUIDELINES.md (copied into content/ by scripts/docs.mjs). */
export function guidelinesMarkdown() {
  return fs.readFileSync(path.join(process.cwd(), "content/GUIDELINES.md"), "utf8");
}

export interface GuidelineSection {
  slug: string;
  title: string;
  markdown: string;
}

/** The guidelines split at each `## ` heading (the intro is its own section). */
export function guidelineSections(): GuidelineSection[] {
  const md = guidelinesMarkdown();
  const parts = md.split(/^## /m);
  const intro = parts.shift() ?? "";
  const slugger = new GithubSlugger();
  const out: GuidelineSection[] = [
    { slug: "overview", title: "Overview", markdown: intro.replace(/^# .*\n/, "").trim() },
  ];
  for (const p of parts) {
    const nl = p.indexOf("\n");
    const title = p.slice(0, nl).trim();
    out.push({ slug: slugger.slug(title).replace(/-+/g, "-"), title, markdown: p.slice(nl + 1).trim() });
  }
  return out;
}

export interface GuidelineRules {
  intro: string[];
  dos: string[];
  donts: string[];
}

/** The bullets of one `### heading` under `## Components`, split into Do / Don't. */
export function componentGuideline(heading: string): GuidelineRules | null {
  const md = guidelinesMarkdown();
  const start = md.indexOf(`\n### ${heading}\n`);
  if (start < 0) return null;
  const rest = md.slice(start + heading.length + 6);
  const end = rest.search(/\n##+ /);
  const body = end < 0 ? rest : rest.slice(0, end);
  const bullets = body
    .split("\n")
    .filter((l) => l.startsWith("- "))
    .map((l) => l.slice(2).trim());
  const rules: GuidelineRules = { intro: [], dos: [], donts: [] };
  for (const b of bullets) {
    if (/^\*\*Do\*\*/.test(b)) rules.dos.push(b.replace(/^\*\*Do\*\*\s*/, ""));
    else if (/^\*\*Don[’']t\*\*/.test(b)) rules.donts.push(b.replace(/^\*\*Don[’']t\*\*\s*/, ""));
    else rules.intro.push(b);
  }
  return rules;
}
