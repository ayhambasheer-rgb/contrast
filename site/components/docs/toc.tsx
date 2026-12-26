"use client";

import * as React from "react";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/utils";

interface Heading {
  id: string;
  text: string;
  level: number;
}

/** "On this page": the h2/h3 headings of the article, with the visible one marked. */
export function TableOfContents() {
  const path = usePathname();
  const [items, setItems] = React.useState<Heading[]>([]);
  const [active, setActive] = React.useState<string | null>(null);
  React.useEffect(() => {
    const els = Array.from(document.querySelectorAll<HTMLElement>("article [data-toc]:is(h2,h3), article .prose-contrast :is(h2,h3)[id]"));
    // eslint-disable-next-line react-hooks/set-state-in-effect -- headings are read from the rendered DOM
    setItems(els.filter((e) => e.id).map((e) => ({ id: e.id, text: e.textContent ?? "", level: e.tagName === "H2" ? 2 : 3 })));
    const io = new IntersectionObserver(
      (entries) => {
        const vis = entries.filter((e) => e.isIntersecting).sort((a, b) => a.boundingClientRect.top - b.boundingClientRect.top);
        if (vis[0]) setActive(vis[0].target.id);
      },
      { rootMargin: "-80px 0px -65% 0px" },
    );
    els.forEach((e) => io.observe(e));
    return () => io.disconnect();
  }, [path]);
  if (items.length < 2) return null;
  return (
    <nav aria-label="On this page" className="flex flex-col gap-xxs">
      <p className="pb-xs text-label-small uppercase tracking-[0.2px]">On this page</p>
      {items.map((h) => (
        <a
          key={h.id}
          href={`#${h.id}`}
          aria-current={active === h.id ? "location" : undefined}
          className={cn(
            "rounded-sm py-[3px] text-body-small transition-colors duration-fast hover:text-text-primary",
            h.level === 3 && "ps-md",
            active === h.id ? "font-semibold text-text-primary" : "text-text-secondary",
          )}
        >
          {h.text}
        </a>
      ))}
    </nav>
  );
}
