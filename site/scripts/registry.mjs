#!/usr/bin/env node
// Writes registry.json: the Contrast theme (CSS variables generated from the
// Dart tokens) and every Contrast web component as shadcn registry items, so
// web projects can `npx shadcn@latest add https://<site>/r/<name>.json`.
// Then `npx shadcn@latest build` writes public/r/*.json.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const tokens = JSON.parse(fs.readFileSync(path.join(root, "lib/generated/tokens.json"), "utf8"));
// Items reference each other by absolute URL (the shadcn CLI needs one). On
// Vercel that is the live site, or the branch's own address in a preview. On
// another host set it: REGISTRY_URL=https://contrast.example.com npm run build.
const vercel = process.env.VERCEL_ENV === "production" ? process.env.VERCEL_PROJECT_PRODUCTION_URL : process.env.VERCEL_BRANCH_URL;
const base = (process.env.REGISTRY_URL ?? (vercel ? `https://${vercel}` : "http://localhost:3000")).replace(/\/$/, "");
const ref = (name) => `${base}/r/${name}.json`;
const kebab = (s) => s.replace(/([a-z0-9])([A-Z])/g, "$1-$2").replace(/([a-z])([0-9])/g, "$1-$2").toLowerCase();
const px = (n) => (n >= 999 ? "9999px" : `${n}px`);
const colour = (c) => (c.alpha === 1 ? c.hex : `rgb(0 0 0 / ${Math.round(c.alpha * 100)}%)`);

const theme = {};
for (const t of tokens.space) theme[`spacing-${kebab(t.name)}`] = px(t.value);
for (const t of tokens.radius) theme[`radius-${kebab(t.name)}`] = px(t.value);
for (const t of tokens.type) {
  const k = kebab(t.name);
  theme[`text-${k}`] = `${t.size}px`;
  theme[`text-${k}--line-height`] = String(t.lineHeight);
  theme[`text-${k}--font-weight`] = String(t.weight);
}
for (const [k, v] of Object.entries(tokens.weights)) theme[`font-weight-${k}`] = String(v);
for (const [k, v] of Object.entries(tokens.leading)) theme[`leading-${k}`] = String(v);
for (const c of tokens.curves) theme[`ease-${kebab(c.name)}`] = c.css;
for (const k of Object.keys(tokens.roles.light)) theme[`color-${kebab(k)}`] = `var(--${kebab(k)})`;
// The platform's own font, as in Flutter.
theme["font-sans"] = 'system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, "Noto Sans", "Noto Sans Arabic", "Geeza Pro", Tahoma, sans-serif';
theme["color-border-control"] = "var(--border-control)";
theme["shadow-floating"] = "var(--shadow-floating-value)";

const roleVars = (set, dark) => {
  const o = {};
  for (const [k, v] of Object.entries(set)) o[kebab(k)] = colour(v);
  o["shadow-floating-value"] = dark ? "0 0 #0000" : `0px ${tokens.shadow.y}px ${tokens.shadow.blur}px ${colour(set.shadow)}`;
  o["border-control"] = "var(--border-subtle)"; // set to var(--border-strong) for a 3:1 edge
  o["border-floating"] = dark ? "var(--border-subtle)" : "transparent";
  for (const t of tokens.size) o[`size-${kebab(t.name)}`] = px(t.value);
  for (const t of tokens.stroke) o[`stroke-${kebab(t.name)}`] = px(t.value);
  for (const t of tokens.opacity) o[`opacity-${kebab(t.name)}`] = String(t.value);
  for (const t of tokens.motion) o[`motion-${kebab(t.name)}`] = `${t.ms}ms`;
  o["motion-spring"] = `${tokens.springRun}ms`;
  return o;
};

const css = {
  "@utility state-layer": {
    position: "relative",
    isolation: "isolate",
    "&::after": { content: '""', position: "absolute", inset: "0", "z-index": "-1", "border-radius": "inherit", background: "currentColor", opacity: "0", "pointer-events": "none", transition: "opacity var(--motion-fast) var(--ease-standard)" },
    "&:focus-visible::after": { opacity: "var(--opacity-focus)" },
    '&:active:not(:disabled, [aria-disabled="true"], [data-disabled])::after': { opacity: "var(--opacity-pressed)" },
  },
  "@utility press-morph": { '&:active:not(:disabled, [aria-disabled="true"])': { "border-radius": "var(--radius-pressed)" } },
  "@utility on-surface": { "--field-fill": "var(--surface-muted)", "--field-line": "transparent" },
  "@utility on-canvas": { "--field-fill": "var(--surface)", "--field-line": "var(--border-control)" },
  "@utility hit-target": {
    position: "relative",
    "&::before": { content: '""', position: "absolute", top: "50%", left: "50%", width: "max(100%, 48px)", height: "max(100%, 48px)", transform: "translate(-50%, -50%)" },
  },
  "@utility tabular": { "font-variant-numeric": "tabular-nums" },
  "@utility scrollbar-none": { "scrollbar-width": "none" },
  "@utility duration-fast": { "transition-duration": "var(--motion-fast)" },
  "@utility duration-quick": { "transition-duration": "var(--motion-quick)" },
  "@utility duration-normal": { "transition-duration": "var(--motion-normal)" },
  "@utility duration-slow": { "transition-duration": "var(--motion-slow)" },
  "@utility duration-spring": { "transition-duration": "var(--motion-spring)" },
  "@keyframes contrast-spin": { to: { transform: "rotate(360deg)" } },
  "@keyframes contrast-indeterminate": { "0%": { "inset-inline-start": "-40%" }, "100%": { "inset-inline-start": "100%" } },
  "@keyframes contrast-typing": { "0%, 80%, 100%": { opacity: "0.3" }, "40%": { opacity: "1" } },
  "@keyframes contrast-settle": { from: { transform: "scale(0.6)" } },
  "@keyframes contrast-toast-in": { from: { opacity: "0", transform: "translateY(16px)" }, to: { opacity: "1", transform: "none" } },
  "@layer base": {
    body: { "background-color": "var(--canvas)", color: "var(--text-primary)" },
    'button:not(:disabled), [role="button"]:not([aria-disabled="true"])': { cursor: "pointer" },
    ":focus-visible": { outline: "2px solid var(--focus)", "outline-offset": "2px" },
    ":where(:dir(ltr))": { "--dir-sign": "1" },
    ":where(:dir(rtl))": { "--dir-sign": "-1" },
  },
};

const files = {
  core: ["icon.tsx", "scope.tsx", "arabic.ts", "spinner.tsx", "tooltip.tsx"],
  buttons: ["buttons.tsx"],
  inputs: ["inputs.tsx"],
  selection: ["selection.tsx"],
  containers: ["containers.tsx"],
  labels: ["labels.tsx"],
  data: ["data.tsx"],
  carousel: ["carousel.tsx"],
  reviews: ["reviews.tsx"],
  tickets: ["tickets.tsx"],
  messaging: ["messaging.tsx"],
  feedback: ["feedback.tsx"],
  navigation: ["navigation.tsx"],
  templates: ["templates.tsx"],
};
// Which groups a group's files import from, read from the files themselves.
const groupOfFile = Object.fromEntries(Object.entries(files).flatMap(([g, fs_]) => fs_.map((f) => [f.replace(/\.tsx?$/, ""), g])));
const deps = Object.fromEntries(
  Object.entries(files).map(([g, fs_]) => {
    const found = new Set(["core"]);
    for (const f of fs_) {
      const src = fs.readFileSync(path.join(root, "components/contrast", f), "utf8");
      // See `slotted` in scope.tsx: shadcn rewrites it in Base UI projects.
      if (/<[A-Z][\w.]* asChild[ >]/.test(src)) throw new Error(`registry: ${f} writes asChild out; spread {...slotted} instead`);
      for (const m of src.matchAll(/from "\.\/([\w-]+)"/g)) if (groupOfFile[m[1]] && groupOfFile[m[1]] !== g) found.add(groupOfFile[m[1]]);
    }
    return [g, g === "core" ? [] : [...found]];
  }),
);
const groupOf = {
  button: "buttons", "icon-button": "buttons", "favorite-button": "buttons", "text-field": "inputs", "search-field": "inputs", "date-field": "inputs", "promo-code-field": "inputs",
  checkbox: "selection", "radio-group": "selection", switch: "selection", chip: "selection", "segmented-control": "selection", "quantity-stepper": "selection", slider: "selection", "range-slider": "selection",
  "suggestion-chip": "selection", "chip-group": "selection", "option-tile": "selection", "select-card": "selection", "option-chip": "selection", "add-on-card": "selection", "checklist-item": "selection",
  card: "containers", "list-tile": "containers", divider: "containers", "section-header": "containers", "icon-bubble": "containers", accordion: "containers",
  badge: "labels", tag: "labels", avatar: "labels", "avatar-group": "labels",
  table: "data", "info-row": "data", "key-value-card": "data", price: "data", timeline: "data",
  "summary-row": "data", "facts-grid": "data", "meter-row": "data", "level-meter": "data", "inclusion-list": "data", "cart-line": "data",
  carousel: "carousel", "page-dots": "carousel",
  stars: "reviews", rating: "reviews", "rating-summary": "reviews", "review-card": "reviews", "rating-input": "reviews",
  ticket: "tickets", "ticket-header": "tickets", "ticket-route": "tickets", "ticket-facts": "tickets", "ticket-lines": "tickets", "ticket-code": "tickets", "stub-ticket": "tickets", pass: "tickets", voucher: "tickets", "code-mark": "tickets",
  "chat-bubble": "messaging", "typing-indicator": "messaging", "chat-composer": "messaging", "chat-note": "messaging", "quick-replies": "messaging", "conversation-tile": "messaging",
  notice: "feedback", toast: "feedback", dialog: "feedback", "bottom-sheet": "feedback", "result-header": "feedback", "action-footer": "feedback", "progress-bar": "feedback", spinner: "feedback", skeleton: "feedback", "empty-state": "feedback", tooltip: "feedback",
  "top-bar": "navigation", "sliver-header": "navigation", "tab-bar": "navigation", "bottom-nav": "navigation", "navigation-rail": "navigation", menu: "navigation", pagination: "navigation", "step-indicator": "navigation", "action-bar": "navigation",
  "list-page": "templates", "detail-page": "templates",
};

const items = [
  {
    name: "contrast-theme",
    type: "registry:theme",
    title: "Contrast theme",
    description: `Contrast's monotone tokens as CSS variables: ${Object.keys(tokens.roles.light).length} colour roles (light + dark), the type scale, space, radius, size, stroke, motion and opacity — generated from the Flutter source.`,
    cssVars: { theme, light: roleVars(tokens.roles.light, false), dark: roleVars(tokens.roles.dark, true) },
    css,
  },
  {
    name: "contrast-core",
    type: "registry:lib",
    title: "Contrast core",
    description: "The class merger tuned to Contrast tokens, the ContrastIcons set (Hugeicons stroke-rounded), Icon, ContrastScope, Spinner and Tooltip.",
    dependencies: ["cn", "radix-ui", "@hugeicons/react", "@hugeicons/core-free-icons"],
    registryDependencies: [ref("contrast-theme")],
    files: [
      { path: "lib/utils.ts", type: "registry:lib", target: "lib/utils.ts" },
      { path: "lib/generated/icons.ts", type: "registry:lib", target: "lib/generated/icons.ts" },
      ...files.core.map((f) => ({ path: `components/contrast/${f}`, type: "registry:component", target: `components/contrast/${f}` })),
    ],
  },
];
for (const [g, fs_] of Object.entries(files)) {
  if (g === "core") continue;
  items.push({
    name: `contrast-${g}`,
    type: "registry:component",
    title: `Contrast ${g}`,
    description: `Contrast ${g} components.`,
    dependencies: ["radix-ui"],
    registryDependencies: [...deps[g].map((d) => ref(`contrast-${d}`)), ...(g === "inputs" ? ["calendar"] : [])],
    files: fs_.map((f) => ({ path: `components/contrast/${f}`, type: "registry:component", target: `components/contrast/${f}` })),
  });
}
for (const [slug, g] of Object.entries(groupOf)) {
  if (slug === g) continue; // the group item already has this name
  items.push({ name: `contrast-${slug}`, type: "registry:component", title: `Contrast ${slug.replace(/-/g, " ")}`, description: `Adds the Contrast ${slug.replace(/-/g, " ")} (from contrast-${g}).`, registryDependencies: [ref(`contrast-${g}`)] });
}
items.push({
  name: "contrast-all",
  type: "registry:component",
  title: "Contrast — every component",
  description: `All ${Object.keys(groupOf).length} Contrast web components and the theme.`,
  registryDependencies: Object.keys(files).filter((g) => g !== "core").map((g) => ref(`contrast-${g}`)),
  files: [{ path: "components/contrast/index.ts", type: "registry:component", target: "components/contrast/index.ts" }],
});

const twice = items.map((i) => i.name).filter((n, i, all) => all.indexOf(n) !== i);
if (twice.length) throw new Error(`registry: two items named ${twice.join(", ")}`);

const out = { $schema: "https://ui.shadcn.com/schema/registry.json", name: "contrast", homepage: "https://github.com/ayhambasheer-rgb/contrast", items };
fs.writeFileSync(path.join(root, "registry.json"), JSON.stringify(out, null, 2) + "\n");
console.log(`registry: ${items.length} items (base ${base}) -> registry.json`);
