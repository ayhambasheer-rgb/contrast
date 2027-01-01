"use client";

import * as React from "react";
import { DropdownMenu as M } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { IconButton, type IconButtonVariant } from "./buttons";
import { Spinner } from "./spinner";
import { badgeCount } from "./labels";
import { QuantityStepper } from "./selection";
import { slotted, useScopeAttrs, useWords } from "./scope";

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
  const say = useWords();
  return (
    <header className={cn("bg-canvas", className)}>
      <div className="relative flex h-[64px] items-center gap-sm px-xs">
        {leading ?? (onBack && <IconButton icon="back" semanticLabel={say("Back")} variant="surface" onClick={onBack} />)}
        {title && (
          <h1 className={cn("min-w-0 flex-1 truncate text-title-large", !onBack && !leading && "ps-md", centerTitle && "text-center")}>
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

/** ContrastTopBar.home: menu on the start edge (and one more button, `beside`), the mark centred, search on the end edge. */
export function TopBarHome({ onSearch, onMenu, beside, mark, title, bottom, className }: { onSearch?: () => void; onMenu?: () => void; beside?: React.ReactNode; mark?: React.ReactNode; title?: string; bottom?: React.ReactNode; className?: string }) {
  const say = useWords();
  return (
    <header className={cn("bg-canvas", className)}>
      <div className="relative flex h-[64px] items-center justify-between px-xs">
        <div className="flex items-center">
          <IconButton icon="menu" semanticLabel={say("Menu")} variant="surface" onClick={onMenu} />
          {beside}
        </div>
        <div className="absolute left-1/2 flex -translate-x-1/2 items-center gap-sm">
          {mark ?? <ContrastMark />}
          {title && <span className="text-title-large">{title}</span>}
        </div>
        <IconButton icon="search" semanticLabel={say("Search")} variant="surface" onClick={onSearch} />
      </div>
      {bottom}
    </header>
  );
}

/** The Contrast mark: a circle, half black. */
export function ContrastMark({ size = 28, className }: { size?: number; className?: string }) {
  return (
    <svg role="img" aria-label="Contrast" width={size} height={size} viewBox="0 0 32 32" className={cn("shrink-0 text-text-primary", className)}>
      {/* tool/generate_logo.py: a half ring and the half disc that answers it. Never mirrored in RTL. */}
      <path d="M20 0a16 16 0 0 0 0 32V24a8 8 0 0 1 0-16ZM20 8a8 8 0 0 1 0 16Z" fill="currentColor" />
    </svg>
  );
}

/** The Contrast logo: the mark, then the name in lowercase, drawn as outlines (docs/brand/logo.svg). */
export function ContrastLogo({ height = 24, className }: { height?: number; className?: string }) {
  return (
    <svg role="img" aria-label="Contrast" width={(height * 141.1) / 32} height={height} viewBox="0 0 141.1 32" fill="currentColor" className={cn("shrink-0 text-text-primary", className)}>
      <path transform="translate(-4)" d="M20 0a16 16 0 0 0 0 32V24a8 8 0 0 1 0-16ZM20 8a8 8 0 0 1 0 16Z" />
      <path transform="translate(30.73)" d="M8.92 24.33C12.51 24.33 15.17 22.38 15.86 19.19L12.38 18.46C11.99 20.19 10.78 21.31 8.94 21.31C6.35 21.31 5.07 19.03 5.07 16.07C5.07 13.08 6.35 10.82 8.94 10.82C10.75 10.82 11.94 11.89 12.34 13.55L15.81 12.82C15.13 9.7 12.48 7.8 8.92 7.8C4.25 7.8 1.27 11.11 1.27 16.09C1.27 21.01 4.25 24.33 8.92 24.33ZM24.96 24.33C29.63 24.33 32.62 21.01 32.62 16.09C32.62 11.11 29.63 7.8 24.96 7.8C20.3 7.8 17.32 11.11 17.32 16.09C17.32 21.01 20.3 24.33 24.96 24.33ZM24.96 21.31C22.37 21.31 21.11 18.99 21.11 16.07C21.11 13.12 22.37 10.82 24.96 10.82C27.57 10.82 28.84 13.12 28.84 16.07C28.84 18.99 27.57 21.31 24.96 21.31ZM38.56 14.63C38.56 12.31 39.99 10.96 41.98 10.96C43.93 10.96 45.1 12.25 45.1 14.4V24H48.82V13.82C48.82 9.97 46.65 7.8 43.36 7.8C41.01 7.8 39.35 8.94 38.41 11.19L38.36 8H34.84V24H38.56ZM59.15 8H56.06V4.19H52.34V8H50.06V10.92H52.34V19.81C52.34 22.64 54.04 24.21 57.1 24.21C57.89 24.21 58.78 24.11 59.59 23.87L59 20.99C58.65 21.08 57.99 21.18 57.65 21.18C56.51 21.18 56.06 20.65 56.06 19.49V10.92H59.15ZM61.07 24H64.79V14.58C64.79 12.55 66.32 11.12 68.4 11.12C69.06 11.12 69.84 11.22 70.16 11.31V7.89C69.8 7.83 69.21 7.79 68.8 7.79C66.97 7.79 65.42 8.83 64.85 10.68H64.68V8H61.07ZM76.14 24.33C78.63 24.33 80.15 23.17 80.85 21.8H81V24H84.56V13.31C84.56 9.04 81.04 7.8 78.03 7.8C74.83 7.8 72.19 9.16 71.25 11.98L74.7 12.68C75.09 11.62 76.19 10.66 78.05 10.66C79.87 10.66 80.84 11.58 80.84 13.14V13.21C80.84 14.31 79.67 14.35 76.89 14.65C73.8 14.98 70.79 15.9 70.79 19.51C70.79 22.65 73.1 24.33 76.14 24.33ZM77.1 21.57C75.53 21.57 74.4 20.85 74.4 19.46C74.4 18 75.66 17.39 77.33 17.16C78.29 17.03 80.37 16.77 80.87 16.37V18.26C80.87 20.04 79.39 21.57 77.1 21.57ZM93.54 24.33C97.57 24.33 100.41 22.24 100.41 19.21C100.41 16.96 98.96 15.53 95.93 14.88L93.21 14.31C91.58 13.95 90.93 13.37 90.93 12.44C90.93 11.35 92.13 10.58 93.71 10.58C95.43 10.58 96.34 11.46 96.71 12.58L100.03 11.92C99.39 9.45 97.29 7.8 93.67 7.8C89.83 7.8 87.21 9.7 87.21 12.67C87.21 15.01 88.69 16.49 91.71 17.14L94.44 17.73C95.9 18.05 96.6 18.63 96.6 19.56C96.6 20.65 95.44 21.48 93.61 21.48C91.79 21.48 90.68 20.72 90.25 19.13L86.77 19.79C87.33 22.7 89.86 24.33 93.54 24.33ZM109.96 8H106.87V4.19H103.14V8H100.87V10.92H103.14V19.81C103.14 22.64 104.85 24.21 107.91 24.21C108.7 24.21 109.58 24.11 110.4 23.87L109.81 20.99C109.46 21.08 108.8 21.18 108.45 21.18C107.32 21.18 106.87 20.65 106.87 19.49V10.92H109.96Z" />
    </svg>
  );
}

/**
 * ContrastSliverHeader: a pinned header, solid at rest, frosted (canvas at
 * 85% over a blur) once content scrolls under it.
 */
export function FrostedHeader({ title, onBack, actions = [], revealTitle, scrollRoot, className }: { title: string; onBack?: () => void; actions?: TopBarAction[]; revealTitle?: boolean; scrollRoot?: React.RefObject<HTMLElement | null>; className?: string }) {
  const say = useWords();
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
        "sticky top-0 z-20 transition-[background-color] duration-normal",
        scrolled ? "bg-[color-mix(in_srgb,var(--canvas)_85%,transparent)] backdrop-blur-[16px]" : "bg-canvas",
        className,
      )}
    >
      <div className="flex h-[64px] items-center gap-sm px-xs">
        {onBack && <IconButton icon="back" semanticLabel={say("Back")} variant="surface" onClick={onBack} />}
        <h1
          aria-hidden={revealTitle && !scrolled ? true : undefined}
          className={cn("min-w-0 flex-1 truncate text-title-large transition-opacity duration-normal", !onBack && "ps-md", revealTitle && !scrolled && "opacity-0")}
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

/** ContrastTabBar: labels on the page; a 32px outlined pill slides behind the selected tab. */
export function TabBar({ labels, value, onValueChange, className, label = "Sections" }: { labels: string[]; value: number; onValueChange: (i: number) => void; className?: string; label?: string }) {
  const say = useWords();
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
    <div ref={listRef} role="tablist" aria-label={say(label)} className={cn("scrollbar-none relative flex overflow-x-auto px-md", className)}>
      {rect && (
        <span
          aria-hidden
          className="absolute top-[8px] h-[32px] rounded-control border-[1.5px] border-border-selected bg-surface-selected transition-[inset-inline-start,width] duration-normal ease-standard"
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
            "relative z-10 h-[48px] shrink-0 whitespace-nowrap rounded-control px-lg text-label-large focus-visible:outline-offset-[-6px]",
            i === value ? "text-on-surface-selected" : "text-text-primary",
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

/** The glyph with its count; the count is ringed in the colour behind it. */
function DestIcon({ d, selected, badge }: { d: Destination; selected: boolean; badge: string }) {
  return (
    <span className="relative inline-flex">
      <Icon name={selected ? d.selectedIcon ?? d.icon : d.icon} />
      {d.badgeCount !== undefined && d.badgeCount > 0 && (
        <span className={cn("tabular absolute -end-[8px] -top-[6px] flex h-[16px] min-w-[16px] items-center justify-center rounded-full px-xs text-label-small font-bold ring-2 transition-colors duration-slow", badge)}>
          {badgeCount(d.badgeCount, 9)}
        </span>
      )}
    </span>
  );
}

const destLabel = (d: Destination) => (d.badgeCount ? `${d.label}, ${badgeCount(d.badgeCount, 9)}` : d.label);
const onPaper = "bg-surface-inverse text-on-surface-inverse ring-on-surface-inverse";
const onInk = "bg-on-surface-inverse text-surface-inverse ring-surface-inverse";

export interface BottomNavProps {
  destinations: Destination[];
  value: number;
  onValueChange: (i: number) => void;
  /** island (default): a frosted ink pill that hugs its tabs; docked: a full-width ink bar with every label. */
  variant?: "island" | "docked";
  className?: string;
  label?: string;
}

/**
 * ContrastBottomNav: 3–5 top-level sections. On the island the current tab is a
 * white pill that slides; the others show their icon only and keep their name
 * for screen readers and long press.
 */
export function BottomNav({ destinations, value, onValueChange, variant = "island", className, label = "Main" }: BottomNavProps) {
  const say = useWords();
  const n = destinations.length;
  if (variant === "docked") {
    return (
      <nav aria-label={say(label)} className={cn("bg-surface-inverse pb-[env(safe-area-inset-bottom)] text-on-surface-inverse", className)}>
        <ul className="flex min-h-[80px] items-stretch">
          {destinations.map((d, i) => {
            const sel = i === value;
            return (
              <li key={d.label} className="flex flex-1">
                <button
                  type="button"
                  aria-current={sel ? "page" : undefined}
                  aria-label={destLabel(d)}
                  onClick={() => onValueChange(i)}
                  className="flex min-w-[48px] flex-1 flex-col items-center justify-center gap-xs focus-visible:outline-offset-[-4px] focus-visible:outline-on-surface-inverse"
                >
                  <span className={cn("flex h-[32px] w-[64px] items-center justify-center rounded-control transition-colors duration-normal ease-standard", sel && "bg-on-surface-inverse text-surface-inverse")}>
                    <DestIcon d={d} selected={sel} badge={sel ? onPaper : onInk} />
                  </span>
                  <span className={cn("max-w-full truncate text-label-medium", sel && "font-bold")}>{d.label}</span>
                </button>
              </li>
            );
          })}
        </ul>
      </nav>
    );
  }
  // The current tab takes 1.8 shares, the others one each.
  const grow = 0.8;
  const unit = `((100% - 12px) / ${n + grow})`;
  return (
    <nav aria-label={say(label)} className={cn("pointer-events-none flex justify-center px-lg pt-sm pb-lg", className)}>
      <ul
        className="pointer-events-auto relative flex h-[72px] max-w-full items-stretch rounded-control bg-[color-mix(in_srgb,var(--surface-inverse)_85%,transparent)] p-[6px] text-on-surface-inverse backdrop-blur-[16px]"
        style={{ width: 56 * (n + grow) + 12 }}
      >
        <li
          aria-hidden
          className="absolute top-[6px] bottom-[6px] rounded-control bg-on-surface-inverse transition-[inset-inline-start] duration-spring ease-spring"
          style={{ width: `calc(${unit} * ${1 + grow})`, insetInlineStart: `calc(6px + ${unit} * ${value})` }}
        />
        {destinations.map((d, i) => {
          const sel = i === value;
          return (
            <li key={d.label} className="relative flex min-w-0 basis-0 transition-[flex-grow] duration-spring ease-spring" style={{ flexGrow: sel ? 1 + grow : 1 }}>
              <button
                type="button"
                title={sel ? undefined : d.label}
                aria-current={sel ? "page" : undefined}
                aria-label={destLabel(d)}
                onClick={() => onValueChange(i)}
                className={cn(
                  "flex min-w-0 flex-1 flex-col items-center justify-center rounded-control px-sm transition-colors duration-slow focus-visible:outline-offset-[-2px]",
                  sel ? "text-surface-inverse" : "text-on-surface-inverse focus-visible:outline-on-surface-inverse",
                )}
              >
                <DestIcon d={d} selected={sel} badge={sel ? onPaper : onInk} />
                <span aria-hidden className={cn("max-w-full truncate text-label-medium font-bold transition-[max-height,opacity,margin] duration-spring ease-spring", sel ? "mt-xxs max-h-[18px] opacity-100" : "max-h-none h-0 opacity-0")}>
                  {d.label}
                </span>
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
  const say = useWords();
  return (
    <nav aria-label={say(label)} className={cn("flex w-[80px] flex-col items-center gap-md border-e border-border-subtle bg-canvas py-lg", className)}>
      {leading && <div className="mb-md">{leading}</div>}
      <ul className="flex flex-col gap-md">
        {destinations.map((d, i) => {
          const sel = i === value;
          return (
            <li key={d.label}>
              <button type="button" aria-current={sel ? "page" : undefined} aria-label={destLabel(d)} onClick={() => onValueChange(i)} className="flex w-[72px] flex-col items-center gap-xxs rounded-lg py-xxs">
                <span className={cn("flex h-[32px] w-[56px] items-center justify-center rounded-control transition-colors duration-normal", sel ? "bg-selected text-on-selected" : "text-text-secondary")}>
                  <DestIcon d={d} selected={sel} badge={sel ? "bg-on-selected text-selected ring-selected" : "bg-selected text-on-selected ring-canvas"} />
                </span>
                <span className={cn("text-label-medium", sel ? "font-bold text-text-primary" : "text-text-secondary")}>{d.label}</span>
              </button>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

/* ── Action bar ───────────────────────────────────────────────────────── */

export interface ActionBarProps {
  /** The action, as a verb: on a pill or the full bar, and always read by screen readers. */
  actionLabel: string;
  onAction?: () => void;
  price?: string;
  /** What the price is for ("/ night"). */
  unit?: string;
  /** The struck price before a discount. */
  original?: string;
  /** arrow (a round button), label (a pill) or full (the whole bar is one button). */
  variant?: "arrow" | "label" | "full";
  loading?: boolean;
  disabled?: boolean;
  /** Outlined, for undoing what the bar did. */
  quiet?: boolean;
  /** How many are in the basket: a stepper takes the action's place. */
  quantity?: number;
  onQuantity?: (q: number) => void;
  maxQuantity?: number;
  className?: string;
}

/** ContrastActionBar: a floating frosted ink pill with a price and the one action of a detail page. The whole bar takes the tap. */
export function ActionBar({ actionLabel, onAction, price, unit, original, variant = "arrow", loading, disabled, quiet, quantity, onQuantity, maxQuantity = 9, className }: ActionBarProps) {
  const say = useWords();
  const counting = quantity !== undefined;
  const full = variant === "full";
  const Comp: React.ElementType = counting ? "div" : "button";
  const money = (
    <span className="flex min-w-0 flex-1 items-baseline gap-xs overflow-hidden whitespace-nowrap">
      {price && <span className="tabular text-title-large">{price}</span>}
      {unit && <span className="text-label-medium font-bold">{unit}</span>}
      {original && (
        <s className="tabular ms-xs text-label-large font-bold">
          <span className="sr-only">{say("Was")} </span>
          {original}
        </s>
      )}
    </span>
  );
  return (
    <div className={cn("px-lg pb-[max(16px,env(safe-area-inset-bottom))]", className)}>
      <Comp
        type={counting ? undefined : "button"}
        aria-busy={loading || undefined}
        disabled={counting ? undefined : disabled}
        onClick={counting || loading ? undefined : onAction}
        className={cn(
          "flex h-[64px] w-full items-center gap-sm rounded-control bg-[color-mix(in_srgb,var(--surface-inverse)_85%,transparent)] text-start text-on-surface-inverse backdrop-blur-[16px] disabled:cursor-not-allowed",
          full ? "justify-center px-xl" : "ps-xl pe-xs",
          !counting && "state-layer",
        )}
      >
        {full ? (
          loading ? (
            <Spinner size={20} semanticLabel={say("{label}, loading", { label: actionLabel })} />
          ) : (
            <span className={cn("truncate text-label-large font-bold", disabled && "opacity-[var(--opacity-secondary)]")}>{actionLabel}</span>
          )
        ) : (
          <>
            {money}
            {counting ? (
              <span className="rounded-control bg-surface p-xs text-text-primary">
                <QuantityStepper value={quantity} max={maxQuantity} semanticLabel={actionLabel} onValueChange={(q) => onQuantity?.(q)} />
              </span>
            ) : (
              <span
                className={cn(
                  "flex h-[56px] shrink-0 items-center justify-center rounded-control text-title-medium font-bold",
                  variant === "arrow" ? "w-[56px]" : "w-[160px] px-sm",
                  quiet
                    ? "border border-on-surface-inverse"
                    : disabled
                      ? "bg-[color-mix(in_srgb,currentColor_16%,transparent)] opacity-[var(--opacity-secondary)]"
                      : "bg-on-surface-inverse text-surface-inverse",
                )}
              >
                {loading ? <Spinner size={20} decorative /> : variant === "arrow" ? <Icon name="forward" /> : <span className="truncate">{actionLabel}</span>}
                {(loading || variant === "arrow") && <span className="sr-only">{loading ? say("{label}, loading", { label: actionLabel }) : actionLabel}</span>}
              </span>
            )}
          </>
        )}
      </Comp>
    </div>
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
  const say = useWords();
  const attrs = useScopeAttrs();
  return (
    <M.Root defaultOpen={defaultOpen} modal={false} dir={attrs.dir}>
      <M.Trigger {...slotted}>
        <IconButton icon={icon} semanticLabel={say(semanticLabel)} variant={variant} noTooltip />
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
  const say = useWords();
  return (
    <nav aria-label={say("Pages")} className={cn("flex items-center gap-sm", className)}>
      <IconButton icon="chevronBack" semanticLabel={say("Previous page")} variant="outlined" disabled={page <= 1} onClick={() => onPageChange(page - 1)} noTooltip />
      <span aria-live="polite" className="tabular inline-flex h-[40px] items-center rounded-control bg-surface-muted px-lg text-label-large">
        {say("Page {n} of {count}", { n: page, count: pageCount })}
      </span>
      <IconButton icon="chevronForward" semanticLabel={say("Next page")} variant="outlined" disabled={page >= pageCount} onClick={() => onPageChange(page + 1)} noTooltip />
    </nav>
  );
}

/** ContrastStepIndicator: "Step x of y · Name" over a row of segments. */
export function StepIndicator({ steps, current, className }: { steps: string[]; current: number; className?: string }) {
  const say = useWords();
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      <p className="tabular text-label-medium text-text-secondary">
        {say("Step {n} of {count}", { n: current + 1, count: steps.length })} · <span aria-current="step">{steps[current]}</span>
      </p>
      <div aria-hidden className="flex gap-xs">
        {steps.map((s, i) => (
          <span key={s} className={cn("h-[4px] flex-1 rounded-sm transition-colors duration-normal", i <= current ? "bg-selected" : "bg-border-subtle")} />
        ))}
      </div>
    </div>
  );
}
