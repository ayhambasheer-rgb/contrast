import { components, categories } from "./components";
import { patterns } from "./patterns";

export interface NavItem {
  title: string;
  href: string;
  /** Extra words the command palette matches. */
  keywords?: string;
}
export interface NavSection {
  title: string;
  items: NavItem[];
  /** Grouped sub-lists (components by category). */
  groups?: { title: string; items: NavItem[] }[];
}

export const foundations: NavItem[] = [
  { title: "Colour", href: "/docs/foundations/colour", keywords: "palette roles contrast ratio grey" },
  { title: "Typography", href: "/docs/foundations/typography", keywords: "type scale font arabic" },
  { title: "Spacing", href: "/docs/foundations/spacing", keywords: "space grid padding" },
  { title: "Radius & shape", href: "/docs/foundations/radius", keywords: "pill corners shape" },
  { title: "Elevation", href: "/docs/foundations/elevation", keywords: "shadow floating" },
  { title: "Stroke", href: "/docs/foundations/stroke", keywords: "border hairline focus" },
  { title: "Motion", href: "/docs/foundations/motion", keywords: "duration easing animation reduce" },
  { title: "Icons", href: "/docs/foundations/icons", keywords: "hugeicons glyph" },
];

export const guidelineNav: NavItem[] = [
  { title: "Overview", href: "/docs/guidelines/overview" },
  { title: "Principles", href: "/docs/guidelines/principles" },
  { title: "Colour in monotone", href: "/docs/guidelines/colour-in-monotone" },
  { title: "Typography", href: "/docs/guidelines/typography" },
  { title: "Layout & spacing", href: "/docs/guidelines/layout-spacing" },
  { title: "Iconography & imagery", href: "/docs/guidelines/iconography-imagery" },
  { title: "Components", href: "/docs/guidelines/components" },
  { title: "Patterns", href: "/docs/guidelines/patterns" },
  { title: "The Contrast logo", href: "/docs/guidelines/the-contrast-logo", keywords: "brand mark icon favicon" },
  { title: "Theming & extending", href: "/docs/guidelines/theming-extending" },
  { title: "Contribution & versioning", href: "/docs/guidelines/contribution-versioning" },
];

export const nav: NavSection[] = [
  {
    title: "Getting started",
    items: [
      { title: "Introduction", href: "/docs", keywords: "principles monotone" },
      { title: "Installation", href: "/docs/getting-started", keywords: "flutter pubspec theme install registry shadcn web" },
      { title: "Contrast Studio", href: "/docs/studio", keywords: "brand wizard logo colour generate theme local preview" },
      { title: "Use with Claude Code", href: "/docs/claude-code", keywords: "plugin skill hook checker" },
      { title: "Live Flutter gallery", href: "/docs/gallery", keywords: "flutter web iframe" },
    ],
  },
  { title: "Foundations", items: foundations },
  {
    title: "Components",
    items: [{ title: "Overview", href: "/docs/components" }],
    groups: categories.map((cat) => ({
      title: cat,
      items: components.filter((c) => c.category === cat).map((c) => ({ title: c.name, href: `/docs/components/${c.slug}`, keywords: `${c.react} ${c.dart.join(" ")}` })),
    })),
  },
  {
    title: "Patterns",
    items: [{ title: "Overview", href: "/docs/patterns" }, ...patterns.map((p) => ({ title: p.name, href: `/docs/patterns/${p.slug}`, keywords: "screen template block" }))],
  },
  { title: "Guidelines", items: guidelineNav },
];

export function flatNav(): NavItem[] {
  return nav.flatMap((s) => [...s.items, ...(s.groups?.flatMap((g) => g.items) ?? [])]);
}

/** Previous / next pages in reading order. */
export function neighbours(href: string) {
  const all = flatNav();
  const i = all.findIndex((x) => x.href === href);
  return { prev: i > 0 ? all[i - 1] : undefined, next: i >= 0 && i < all.length - 1 ? all[i + 1] : undefined };
}
