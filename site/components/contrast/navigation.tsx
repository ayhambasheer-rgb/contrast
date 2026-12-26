"use client";

import * as React from "react";
import { DropdownMenu as M } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { IconButton, type IconButtonVariant } from "./buttons";
import { badgeCount } from "./labels";
import { useScopeAttrs } from "./scope";

/* ── Top bar ──────────────────────────────────────────────────────────── */

export interface TopBarAction {
  icon: ContrastIconName;
  label: string;
  onClick?: () => void;
}

export interface TopBarProps {
  title?: string;
  onBack?: () => void;
  /** Up to two actions on the end edge. */
  actions?: TopBarAction[];
  leading?: React.ReactNode;
  /** Tabs under the bar. */
  bottom?: React.ReactNode;
  centerTitle?: boolean;
  className?: string;
}

/** ContrastTopBar: the 64px header — back on the start edge, the title, ≤ 2 actions on the end. */
export function TopBar({ title, onBack, actions = [], leading, bottom, centerTitle, className }: TopBarProps) {
  return (
    <header className={cn("bg-canvas", className)}>
      <div className="relative flex h-[64px] items-center gap-sm px-xs">
        {leading ?? (onBack && <IconButton icon="back" semanticLabel="Back" variant="surface" onClick={onBack} />)}
        {title && (
          <h1 className={cn("min-w-0 flex-1 truncate text-title-large font-bold", !onBack && !leading && "ps-md", centerTitle && "text-center")}>
            {title}
          </h1>
        )}
        <div className="ms-auto flex items-center">
          {actions.slice(0, 2).map((a) => (
            <IconButton key={a.label} icon={a.icon} semanticLabel={a.label} variant="surface" onClick={a.onClick} />
          ))}
        </div>
      </div>
      {bottom}
    </header>
  );
}

/** ContrastTopBar.home: search on the start edge, the mark centred, menu on the end edge. */
export function TopBarHome({ onSearch, onMenu, mark, title, bottom, className }: { onSearch?: () => void; onMenu?: () => void; mark?: React.ReactNode; title?: string; bottom?: React.ReactNode; className?: string }) {
  return (
    <header className={cn("bg-canvas", className)}>
      <div className="relative flex h-[64px] items-center justify-between px-xs">
        <IconButton icon="search" semanticLabel="Search" variant="surface" onClick={onSearch} />
        <div className="absolute left-1/2 flex -translate-x-1/2 items-center gap-sm">
          {mark ?? <ContrastMark />}
          {title && <span className="text-title-large font-bold">{title}</span>}
        </div>
        <IconButton icon="menu" semanticLabel="Menu" variant="surface" onClick={onMenu} />
      </div>
      {bottom}
    </header>
  );
}

/** The Contrast mark: a circle, half black. */
export function ContrastMark({ size = 28, className }: { size?: number; className?: string }) {
  return (
    <svg role="img" aria-label="Contrast" width={size} height={size} viewBox="0 0 24 24" className={cn("shrink-0 text-text-primary", className)}>
      <circle cx="12" cy="12" r="10" fill="none" stroke="currentColor" strokeWidth="2.4" />
      <path d="M12 2a10 10 0 0 0 0 20z" fill="currentColor" />
    </svg>
  );
}

/**
 * ContrastSliverHeader: a pinned header, solid at rest, frosted (canvas at
 * 90% over a blur, hairline under it) once content scrolls under it.
 */
export function FrostedHeader({ title, onBack, actions = [], revealTitle, scrollRoot, className }: { title: string; onBack?: () => void; actions?: TopBarAction[]; revealTitle?: boolean; scrollRoot?: React.RefObject<HTMLElement | null>; className?: string }) {
  const [scrolled, setScrolled] = React.useState(false);
  React.useEffect(() => {
    const el = scrollRoot?.current ?? window;
    const read = () => setScrolled(((el as HTMLElement).scrollTop ?? window.scrollY) > 4);
    el.addEventListener("scroll", read, { passive: true });
    read();
    return () => el.removeEventListener("scroll", read);
  }, [scrollRoot]);
  return (
    <header
      className={cn(
        "sticky top-0 z-20 border-b transition-[background-color,border-color] duration-normal",
        scrolled ? "border-border-subtle bg-[color-mix(in_srgb,var(--canvas)_90%,transparent)] backdrop-blur-xl" : "border-transparent bg-canvas",
        className,
      )}
    >
      <div className="flex h-[64px] items-center gap-sm px-xs">
        {onBack && <IconButton icon="back" semanticLabel="Back" variant="surface" onClick={onBack} />}
        <h1
          aria-hidden={revealTitle && !scrolled ? true : undefined}
          className={cn("min-w-0 flex-1 truncate text-title-large font-bold transition-opacity duration-normal", !onBack && "ps-md", revealTitle && !scrolled && "opacity-0")}
        >
          {title}
        </h1>
        {actions.slice(0, 2).map((a) => (
          <IconButton key={a.label} icon={a.icon} semanticLabel={a.label} variant="surface" onClick={a.onClick} />
        ))}
      </div>
    </header>
  );
}

/* ── Tabs ─────────────────────────────────────────────────────────────── */

/** ContrastTabBar: labels on the page; a solid pill slides behind the selected tab. */
export function TabBar({ labels, value, onValueChange, className, label = "Sections" }: { labels: string[]; value: number; onValueChange: (i: number) => void; className?: string; label?: string }) {
  const refs = React.useRef<(HTMLButtonElement | null)[]>([]);
  const [rect, setRect] = React.useState<{ start: number; width: number } | null>(null);
  const listRef = React.useRef<HTMLDivElement>(null);
  React.useLayoutEffect(() => {
    const measure = () => {
      const el = refs.current[value];
      const list = listRef.current;
      if (!el || !list) return;
      const rtl = getComputedStyle(list).direction === "rtl";
      const start = rtl ? list.scrollWidth - (el.offsetLeft + el.offsetWidth) : el.offsetLeft;
      setRect({ start, width: el.offsetWidth });
      el.scrollIntoView?.({ block: "nearest", inline: "nearest" });
    };
    measure();
    const ro = new ResizeObserver(measure);
    if (listRef.current) ro.observe(listRef.current);
    return () => ro.disconnect();
  }, [value, labels]);
  const key = (e: React.KeyboardEvent, i: number) => {
    const rtl = getComputedStyle(e.currentTarget).direction === "rtl";
    let n = i;
    if (e.key === (rtl ? "ArrowLeft" : "ArrowRight")) n = (i + 1) % labels.length;
    else if (e.key === (rtl ? "ArrowRight" : "ArrowLeft")) n = (i - 1 + labels.length) % labels.length;
    else if (e.key === "Home") n = 0;
    else if (e.key === "End") n = labels.length - 1;
    else return;
    e.preventDefault();
    onValueChange(n);
    refs.current[n]?.focus();
  };
  return (
    <div ref={listRef} role="tablist" aria-label={label} className={cn("scrollbar-none relative flex overflow-x-auto px-md py-xs", className)}>
      {rect && (
        <span
          aria-hidden
          className="absolute top-[4px] bottom-[4px] rounded-control bg-selected transition-[inset-inline-start,width] duration-normal ease-standard"
          style={{ insetInlineStart: rect.start, width: rect.width }}
        />
      )}
      {labels.map((l, i) => (
        <button
          key={l}
          ref={(el) => {
            refs.current[i] = el;
          }}
          role="tab"
          type="button"
          aria-selected={i === value}
          tabIndex={i === value ? 0 : -1}
          onClick={() => onValueChange(i)}
          onKeyDown={(e) => key(e, i)}
          className={cn(
            "state-layer relative z-10 h-[48px] shrink-0 whitespace-nowrap rounded-control px-lg text-label-large transition-colors duration-normal",
            i === value ? "font-bold text-on-selected" : "font-medium text-text-secondary",
            !rect && i === value && "bg-selected",
          )}
        >
          {l}
        </button>
      ))}
    </div>
  );
}

/* ── Bottom nav / rail ────────────────────────────────────────────────── */

export interface Destination {
  icon: ContrastIconName;
  label: string;
  selectedIcon?: ContrastIconName;
  badgeCount?: number;
}

function DestIcon({ d, selected }: { d: Destination; selected: boolean }) {
  return (
    <span className="relative inline-flex">
      <Icon name={selected ? d.selectedIcon ?? d.icon : d.icon} />
      {d.badgeCount !== undefined && d.badgeCount > 0 && (
        <span className="tabular absolute -top-[6px] -end-[10px] flex h-[18px] min-w-[18px] items-center justify-center rounded-full bg-selected px-[5px] text-[11px] font-semibold leading-none text-on-selected ring-2 ring-surface">
          {badgeCount(d.badgeCount)}
        </span>
      )}
    </span>
  );
}

export interface BottomNavProps {
  destinations: Destination[];
  value: number;
  onValueChange: (i: number) => void;
  /** island (default): a floating pill; docked: a full-width bar with a hairline. */
  variant?: "island" | "docked";
  className?: string;
  label?: string;
}

/** ContrastBottomNav: 3–5 top-level sections. The floating island is the default. */
export function BottomNav({ destinations, value, onValueChange, variant = "island", className, label = "Main" }: BottomNavProps) {
  const island = variant === "island";
  return (
    <nav aria-label={label} className={cn(island ? "px-lg pt-sm pb-lg" : "border-t border-border-subtle bg-surface pb-[env(safe-area-inset-bottom)]", className)}>
      <ul
        className={cn(
          "flex items-stretch",
          island ? "min-h-[64px] rounded-control border border-[var(--border-floating)] bg-surface px-xs shadow-floating" : "min-h-[72px]",
        )}
      >
        {destinations.map((d, i) => {
          const sel = i === value;
          return (
            <li key={d.label} className="flex flex-1">
              <button
                type="button"
                aria-current={sel ? "page" : undefined}
                aria-label={d.badgeCount ? `${d.label}, ${d.badgeCount} new` : d.label}
                onClick={() => onValueChange(i)}
                className="group flex min-w-[48px] flex-1 flex-col items-center justify-center gap-xxs rounded-control py-xs focus-visible:outline-offset-[-2px]"
              >
                <span
                  className={cn(
                    "state-layer flex h-[32px] w-[56px] items-center justify-center rounded-control transition-colors duration-normal ease-standard",
                    sel ? "bg-selected text-on-selected" : "text-text-secondary",
                  )}
                >
                  <DestIcon d={d} selected={sel} />
                </span>
                <span className={cn("max-w-full truncate text-label-medium", sel ? "font-bold text-text-primary" : "font-medium text-text-secondary")}>{d.label}</span>
              </button>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

/** ContrastNavigationRail: the same sections at 600px and wider. */
export function NavigationRail({ destinations, value, onValueChange, leading, className, label = "Main" }: { destinations: Destination[]; value: number; onValueChange: (i: number) => void; leading?: React.ReactNode; className?: string; label?: string }) {
  return (
    <nav aria-label={label} className={cn("flex w-[80px] flex-col items-center gap-md border-e border-border-subtle bg-surface py-lg", className)}>
      {leading && <div className="mb-md">{leading}</div>}
      <ul className="flex flex-col gap-md">
        {destinations.map((d, i) => {
          const sel = i === value;
          return (
            <li key={d.label}>
              <button type="button" aria-current={sel ? "page" : undefined} onClick={() => onValueChange(i)} className="flex w-[72px] flex-col items-center gap-xxs rounded-lg py-xxs">
                <span className={cn("state-layer flex h-[32px] w-[56px] items-center justify-center rounded-control transition-colors duration-normal", sel ? "bg-selected text-on-selected" : "text-text-secondary")}>
                  <DestIcon d={d} selected={sel} />
                </span>
                <span className={cn("text-label-medium", sel ? "font-bold text-text-primary" : "font-medium text-text-secondary")}>{d.label}</span>
              </button>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

/* ── Menu ─────────────────────────────────────────────────────────────── */

export interface MenuItem {
  label: string;
  onSelect?: () => void;
  icon?: ContrastIconName;
  destructive?: boolean;
}

/** ContrastMenu: secondary actions behind "More options"; pill item highlights inset 4px. */
export function Menu({ items, icon = "more", semanticLabel = "More options", variant = "standard", defaultOpen }: { items: MenuItem[]; icon?: ContrastIconName; semanticLabel?: string; variant?: IconButtonVariant; defaultOpen?: boolean }) {
  const attrs = useScopeAttrs();
  return (
    <M.Root defaultOpen={defaultOpen} modal={false} dir={attrs.dir}>
      <M.Trigger asChild>
        <IconButton icon={icon} semanticLabel={semanticLabel} variant={variant} noTooltip />
      </M.Trigger>
      <M.Portal>
        <M.Content
          align="end"
          sideOffset={4}
          className={cn(
            attrs.className,
            "z-50 min-w-[200px] rounded-menu border border-[var(--border-floating)] bg-surface p-xs text-text-primary shadow-floating",
            "data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=open]:zoom-in-95",
          )}
        >
          {items.map((it) => (
            <M.Item
              key={it.label}
              onSelect={it.onSelect}
              className={cn(
                "flex min-h-[48px] cursor-pointer items-center gap-md rounded-control px-md text-body-large outline-none",
                "data-[highlighted]:bg-surface-muted",
                it.destructive && "font-bold",
              )}
            >
              {(it.icon || it.destructive) && <Icon name={it.icon ?? "delete"} size={20} />}
              {it.label}
            </M.Item>
          ))}
        </M.Content>
      </M.Portal>
    </M.Root>
  );
}

/* ── Pagination / steps ───────────────────────────────────────────────── */

/** ContrastPagination: circular previous / next around "Page x of y" in a muted pill. */
export function Pagination({ page, pageCount, onPageChange, className }: { page: number; pageCount: number; onPageChange: (p: number) => void; className?: string }) {
  return (
    <nav aria-label="Pagination" className={cn("flex items-center gap-sm", className)}>
      <IconButton icon="chevronBack" semanticLabel="Previous page" variant="outlined" disabled={page <= 1} onClick={() => onPageChange(page - 1)} noTooltip />
      <span aria-live="polite" className="tabular inline-flex h-[40px] items-center rounded-control bg-surface-muted px-lg text-label-large">
        Page {page} of {pageCount}
      </span>
      <IconButton icon="chevronForward" semanticLabel="Next page" variant="outlined" disabled={page >= pageCount} onClick={() => onPageChange(page + 1)} noTooltip />
    </nav>
  );
}

/** ContrastStepIndicator: pill segments plus "Step x of y · Name". */
export function StepIndicator({ steps, current, className }: { steps: string[]; current: number; className?: string }) {
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      <div aria-hidden className="flex gap-xs">
        {steps.map((s, i) => (
          <span key={s} className={cn("h-[4px] flex-1 rounded-full transition-colors duration-normal", i <= current ? "bg-selected" : "bg-border-subtle")} />
        ))}
      </div>
      <p className="text-label-medium">
        <span className="tabular text-text-secondary">
          Step {current + 1} of {steps.length}
        </span>
        <span className="text-text-secondary"> · </span>
        <span aria-current="step">{steps[current]}</span>
      </p>
    </div>
  );
}
