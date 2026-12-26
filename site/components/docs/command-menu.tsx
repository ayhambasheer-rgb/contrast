"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import { Command, CommandDialog, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList } from "@/components/ui/command";
import { Icon } from "@/components/contrast";
import { nav } from "@/lib/docs/nav";
import { cn } from "@/lib/utils";

/** The ⌘K command palette over every page. */
export function CommandMenu({ className }: { className?: string }) {
  const [open, setOpen] = React.useState(false);
  const router = useRouter();
  React.useEffect(() => {
    const down = (e: KeyboardEvent) => {
      const t = e.target as HTMLElement;
      if (t.isContentEditable || ["INPUT", "TEXTAREA", "SELECT"].includes(t.tagName)) return;
      if ((e.key === "k" && (e.metaKey || e.ctrlKey)) || e.key === "/") {
        e.preventDefault();
        setOpen((o) => !o);
      }
    };
    document.addEventListener("keydown", down);
    return () => document.removeEventListener("keydown", down);
  }, []);
  const go = (href: string) => {
    setOpen(false);
    router.push(href);
  };
  return (
    <>
      <button
        type="button"
        onClick={() => setOpen(true)}
        aria-label="Search documentation"
        className={cn(
          "state-layer flex h-[40px] items-center gap-sm rounded-control bg-surface-muted ps-md pe-xs text-body-medium text-text-secondary",
          className,
        )}
      >
        <Icon name="search" size={20} />
        <span className="flex-1 truncate text-start">Search docs…</span>
        <kbd className="hidden h-[28px] items-center rounded-control border border-border-subtle bg-surface px-sm font-sans text-label-small text-text-secondary sm:inline-flex">
          ⌘K
        </kbd>
      </button>
      <CommandDialog open={open} onOpenChange={setOpen} title="Search documentation" description="Pages, components, patterns and guidelines">
        <Command>
        <CommandInput placeholder="Search pages and components…" />
        <CommandList>
          <CommandEmpty>No results. Try a component name.</CommandEmpty>
          {nav.map((section) => (
            <React.Fragment key={section.title}>
              <CommandGroup heading={section.title}>
                {section.items.map((it) => (
                  <CommandItem key={it.href} value={it.href} keywords={[it.title, section.title, ...(it.keywords?.split(" ") ?? [])]} onSelect={() => go(it.href)}>
                    <Icon name={section.title === "Components" ? "grid" : section.title === "Patterns" ? "layout" : section.title === "Foundations" ? "palette" : "book"} size={20} />
                    {it.title}
                  </CommandItem>
                ))}
              </CommandGroup>
              {section.groups?.map((g) => (
                <CommandGroup key={g.title} heading={`Components · ${g.title}`}>
                  {g.items.map((it) => (
                    <CommandItem key={it.href} value={it.href} keywords={[it.title, g.title, ...(it.keywords?.split(" ") ?? [])]} onSelect={() => go(it.href)}>
                      <Icon name="grid" size={20} />
                      {it.title}
                    </CommandItem>
                  ))}
                </CommandGroup>
              ))}
            </React.Fragment>
          ))}
        </CommandList>
        </Command>
      </CommandDialog>
    </>
  );
}
