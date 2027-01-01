// The artifact build: the same pages and components as the Next site, as a
// single-page app with hash routes (#components-button), relative asset
// paths and no runtime network. Built by `npm run build:artifact`.
import * as React from "react";
import { createRoot } from "react-dom/client";
import "../app/globals.css";
import { SettingsProvider } from "@/components/docs/settings";
import { safeStorage } from "@/lib/site";
import { hashToPath, isRouteHash } from "./routes";
import { usePathname, NotFoundError } from "./shims/next-navigation";

import HomePage from "../app/page";
import DocsLayout from "../app/docs/layout";
import Introduction from "../app/docs/page";
import GettingStarted from "../app/docs/getting-started/page";
import StudioPage from "../app/docs/studio/page";
import ClaudeCode from "../app/docs/claude-code/page";
import Gallery from "../app/docs/gallery/page";
import ComponentsIndex from "../app/docs/components/page";
import PatternsIndex from "../app/docs/patterns/page";
import ComponentPage from "../app/docs/components/[slug]/page";
import FoundationPage from "../app/docs/foundations/[slug]/page";
import GuidelinePage from "../app/docs/guidelines/[slug]/page";
import PatternPage from "../app/docs/patterns/[slug]/page";

// Theme and direction before the first paint (no inline script: CSP).
(() => {
  const d = document.documentElement;
  let t = safeStorage.get("contrast-theme");
  if (t !== "light" && t !== "dark") {
    try {
      t = matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
    } catch {
      t = "light";
    }
  }
  d.classList.remove("light", "dark");
  d.classList.add(t);
  d.dir = safeStorage.get("contrast-dir") === "rtl" ? "rtl" : "ltr";
})();

type Params = { params: Promise<{ slug: string }> };
const dynamic: Record<string, (p: Params) => Promise<React.ReactNode>> = {
  components: ComponentPage,
  foundations: FoundationPage,
  guidelines: GuidelinePage,
  patterns: PatternPage,
};
const fixed: Record<string, () => React.ReactNode> = {
  "/docs": Introduction,
  "/docs/getting-started": GettingStarted,
  "/docs/studio": StudioPage,
  "/docs/claude-code": ClaudeCode,
  "/docs/gallery": Gallery,
  "/docs/components": ComponentsIndex,
  "/docs/patterns": PatternsIndex,
};

function NotFound() {
  return (
    <div className="flex flex-col items-start gap-md py-xxxl">
      <h1 className="text-headline-large">Page not found</h1>
      <p className="text-body-large text-text-secondary">That page does not exist in this preview.</p>
      <a href="#introduction" data-route="" className="underline underline-offset-4">
        Go to the introduction
      </a>
    </div>
  );
}

async function resolve(path: string): Promise<React.ReactNode> {
  if (fixed[path]) return fixed[path]();
  const m = path.match(/^\/docs\/([a-z]+)\/([a-z0-9-]+)$/);
  if (m && dynamic[m[1]]) {
    try {
      return await dynamic[m[1]]({ params: Promise.resolve({ slug: m[2] }) });
    } catch (e) {
      if (e instanceof NotFoundError) return <NotFound />;
      throw e;
    }
  }
  return <NotFound />;
}

function App() {
  const path = usePathname();
  const [page, setPage] = React.useState<{ path: string; node: React.ReactNode } | null>(null);
  React.useEffect(() => {
    if (path === "/") return;
    let alive = true;
    resolve(path).then((node) => {
      if (!alive) return;
      setPage({ path, node });
      window.scrollTo(0, 0);
    });
    return () => {
      alive = false;
    };
  }, [path]);
  React.useEffect(() => {
    if (path === "/") window.scrollTo(0, 0);
  }, [path]);
  if (path === "/") return <HomePage />;
  return <DocsLayout>{page?.path === path ? <React.Fragment key={path}>{page.node}</React.Fragment> : null}</DocsLayout>;
}

// In-page anchors (#examples, TOC, heading links) scroll instead of
// changing the hash, so they never clobber the route.
document.addEventListener(
  "click",
  (e) => {
    if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    const a = (e.target as Element | null)?.closest?.("a");
    if (!a) return;
    const href = a.getAttribute("href") ?? "";
    if (a.hasAttribute("data-route") || /^[a-z]+:/i.test(href)) return;
    if (href.startsWith("#") && isRouteHash(href) && !document.getElementById(href.slice(1))) return;
    e.preventDefault();
    const id = href.includes("#") ? decodeURIComponent(href.slice(href.indexOf("#") + 1)) : "";
    const el = id ? document.getElementById(id) : null;
    if (el) {
      el.scrollIntoView({ block: "start" });
      if (el.matches("main, [tabindex]")) (el as HTMLElement).focus?.();
    }
  },
  true,
);

if (!window.location.hash) history.replaceState(null, "", "#home");
void hashToPath;

createRoot(document.getElementById("root")!).render(
  <SettingsProvider>
    <App />
  </SettingsProvider>,
);
