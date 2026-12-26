"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { nav } from "@/lib/docs/nav";
import { cn } from "@/lib/utils";

function NavLink({ href, title, onNavigate }: { href: string; title: string; onNavigate?: () => void }) {
  const path = usePathname();
  const active = path === href;
  return (
    <Link
      href={href}
      onClick={onNavigate}
      aria-current={active ? "page" : undefined}
      className={cn(
        "flex min-h-[36px] items-center rounded-control px-md text-body-medium transition-colors duration-fast",
        active ? "bg-selected font-semibold text-on-selected" : "state-layer text-text-secondary hover:text-text-primary",
      )}
    >
      {title}
    </Link>
  );
}

/** The left navigation: every section, components grouped by category. */
export function SidebarNav({ onNavigate }: { onNavigate?: () => void }) {
  return (
    <nav aria-label="Documentation" className="flex flex-col gap-xl pb-xxl">
      {nav.map((section) => (
        <div key={section.title} className="flex flex-col gap-xxs">
          <h2 className="px-md pb-xs text-label-small uppercase tracking-[0.2px] text-text-primary">{section.title}</h2>
          {section.items.map((it) => (
            <NavLink key={it.href} {...it} onNavigate={onNavigate} />
          ))}
          {section.groups?.map((g) => (
            <div key={g.title} className="mt-md flex flex-col gap-xxs">
              <h3 className="px-md pb-xxs text-label-small text-text-secondary">{g.title}</h3>
              {g.items.map((it) => (
                <NavLink key={it.href} {...it} onNavigate={onNavigate} />
              ))}
            </div>
          ))}
        </div>
      ))}
    </nav>
  );
}
