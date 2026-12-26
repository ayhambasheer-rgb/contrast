"use client";

import * as React from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { HugeiconsIcon } from "@hugeicons/react";
import { GithubIcon } from "@hugeicons/core-free-icons";
import { Sheet, SheetContent, SheetTitle, SheetTrigger } from "@/components/ui/sheet";
import { ContrastMark, IconButton } from "@/components/contrast";
import { CommandMenu } from "./command-menu";
import { DirToggle, ThemeToggle } from "./settings";
import { SidebarNav } from "./sidebar";
import { cn } from "@/lib/utils";

import { GITHUB } from "@/lib/site";

const links = [
  { href: "/docs", label: "Docs", match: (p: string) => p === "/docs" || p.startsWith("/docs/getting") || p.startsWith("/docs/claude") },
  { href: "/docs/foundations/colour", label: "Foundations", match: (p: string) => p.startsWith("/docs/foundations") },
  { href: "/docs/components", label: "Components", match: (p: string) => p.startsWith("/docs/components") },
  { href: "/docs/patterns", label: "Patterns", match: (p: string) => p.startsWith("/docs/patterns") },
  { href: "/docs/guidelines/overview", label: "Guidelines", match: (p: string) => p.startsWith("/docs/guidelines") },
  { href: "/docs/gallery", label: "Flutter gallery", match: (p: string) => p.startsWith("/docs/gallery") },
];

function MobileNav() {
  const [open, setOpen] = React.useState(false);
  return (
    <Sheet open={open} onOpenChange={setOpen}>
      <SheetTrigger asChild>
        <IconButton icon="menu" semanticLabel="Open navigation" variant="surface" className="lg:hidden" noTooltip />
      </SheetTrigger>
      <SheetContent side="left" aria-describedby={undefined} className="w-[300px] gap-0 border-e border-border-subtle bg-canvas p-0 sm:max-w-[300px]">
        <div className="flex h-[64px] shrink-0 items-center gap-sm border-b border-border-subtle px-xl">
          <ContrastMark size={24} />
          <SheetTitle asChild>
            <span className="text-title-medium font-bold">Contrast</span>
          </SheetTitle>
        </div>
        <div className="overflow-y-auto px-md pt-sm">
          <SidebarNav onNavigate={() => setOpen(false)} />
        </div>
      </SheetContent>
    </Sheet>
  );
}

export function SiteHeader() {
  const path = usePathname();
  return (
    <header className="sticky top-0 z-40 border-b border-border-subtle bg-[color-mix(in_srgb,var(--canvas)_90%,transparent)] backdrop-blur-xl">
      <a href="#main" className="sr-only focus:not-sr-only focus:absolute focus:start-md focus:top-md focus:z-50 focus:rounded-control focus:bg-surface focus:px-lg focus:py-sm">
        Skip to content
      </a>
      <div className="mx-auto flex h-[64px] max-w-[1440px] items-center gap-sm px-sm sm:px-lg">
        <MobileNav />
        <Link href="/" className="flex shrink-0 items-center gap-sm rounded-control px-xs py-xs" aria-label="Contrast home">
          <ContrastMark size={26} />
          <span className="text-title-medium font-bold">Contrast</span>
        </Link>
        <nav aria-label="Main" className="ms-md hidden items-center gap-xxs lg:flex">
          {links.map((l) => {
            const active = l.match(path);
            return (
              <Link
                key={l.href}
                href={l.href}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "flex h-[36px] items-center rounded-control px-md text-label-medium transition-colors duration-fast",
                  active ? "bg-selected font-bold text-on-selected" : "state-layer text-text-secondary hover:text-text-primary",
                )}
              >
                {l.label}
              </Link>
            );
          })}
        </nav>
        <div className="ms-auto flex items-center gap-xxs">
          <CommandMenu className="hidden w-[240px] md:flex xl:w-[280px]" />
          <CommandMenuIcon />
          <a
            href={GITHUB}
            target="_blank"
            rel="noreferrer"
            aria-label="Contrast on GitHub"
            className="state-layer m-[4px] hidden size-[40px] items-center justify-center rounded-full border border-border-subtle bg-surface sm:inline-flex"
          >
            <HugeiconsIcon icon={GithubIcon} size={22} strokeWidth={1.5} aria-hidden />
          </a>
          <DirToggle />
          <ThemeToggle />
        </div>
      </div>
    </header>
  );
}

function CommandMenuIcon() {
  return (
    <IconButton
      icon="search"
      semanticLabel="Search documentation"
      variant="surface"
      className="md:hidden"
      noTooltip
      onClick={() => document.dispatchEvent(new KeyboardEvent("keydown", { key: "k", metaKey: true }))}
    />
  );
}
