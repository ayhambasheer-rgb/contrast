// Maps the Next routes (/docs/components/button) to artifact hash ids
// (#components-button) and back. Hash ids are plain ASCII words joined by
// hyphens, as the artifact host requires.

const sections = ["components", "foundations", "patterns", "guidelines"] as const;

export function pathToHash(path: string): string {
  const p = path.replace(/[?#].*$/, "").replace(/\/+$/, "") || "/";
  if (p === "/") return "#home";
  if (p === "/docs") return "#introduction";
  const m = p.match(/^\/docs\/([a-z-]+)(?:\/([a-z0-9-]+))?$/);
  if (!m) return "#home";
  return m[2] ? `#${m[1]}-${m[2]}` : `#${m[1]}`;
}

export function hashToPath(hash: string): string {
  const h = hash.replace(/^#/, "");
  if (!h || h === "home") return "/";
  if (h === "introduction") return "/docs";
  for (const s of sections) {
    if (h === s) return `/docs/${s}`;
    if (h.startsWith(`${s}-`)) return `/docs/${s}/${h.slice(s.length + 1)}`;
  }
  return `/docs/${h}`;
}

/** Whether a hash names a route (rather than a heading on the page). */
export function isRouteHash(hash: string) {
  const h = hash.replace(/^#/, "");
  return ["home", "introduction", "getting-started", "studio", "claude-code", "gallery", ...sections].includes(h) || sections.some((s) => h.startsWith(`${s}-`));
}
