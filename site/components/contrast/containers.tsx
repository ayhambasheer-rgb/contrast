"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { useWords } from "./scope";

/* ── Card ─────────────────────────────────────────────────────────────── */

export interface CardProps extends Omit<React.HTMLAttributes<HTMLElement>, "onClick"> {
  /** outlined: white with a hairline (default). filled: the muted surface; quiet grouping on a white sheet. */
  variant?: "outlined" | "filled";
  /** Makes the whole card one target. */
  onClick?: () => void;
  /** 1.5px rim drawn over the content (the layout never shifts; the card stays white). */
  selected?: boolean;
  /** Media clipped to the top corners. */
  media?: React.ReactNode;
  /** Inner padding (16 by default). */
  padding?: "none" | "md" | "lg" | "xl";
  /** Announced when the card is tappable. */
  semanticLabel?: string;
}

const pad = { none: "p-none", md: "p-md", lg: "p-lg", xl: "p-xl" };

/** ContrastCard: 20px corners, a hairline, no shadow. */
export function Card({ variant = "outlined", onClick, selected, media, padding = "lg", semanticLabel, className, children, ...rest }: CardProps) {
  const Comp: React.ElementType = onClick ? "button" : "div";
  return (
    <Comp
      type={onClick ? "button" : undefined}
      onClick={onClick}
      aria-label={semanticLabel}
      aria-pressed={onClick && selected !== undefined ? selected : undefined}
      className={cn(
        "relative block w-full rounded-card border border-border-subtle text-start text-text-primary",
        variant === "filled" ? "on-canvas border-transparent bg-surface-muted" : "on-surface bg-surface",
        onClick && "state-layer",
        className,
      )}
      {...rest}
    >
      {/* Only the media and edge-to-edge content are clipped, so the rim can sit on the edge. */}
      {media && <div className="overflow-hidden rounded-t-[19px]">{media}</div>}
      <div className={cn(pad[padding], padding === "none" && !media && "overflow-hidden rounded-[19px]")}>{children}</div>
      {selected && <span aria-hidden className="pointer-events-none absolute -inset-px rounded-card border-[1.5px] border-border-selected" />}
    </Comp>
  );
}

/* ── List tile ────────────────────────────────────────────────────────── */

export interface ListTileProps {
  title: string;
  subtitle?: string;
  /** A leading visual (avatar, image). */
  leading?: React.ReactNode;
  leadingIcon?: ContrastIconName;
  /** Trailing value, switch or tag. */
  trailing?: React.ReactNode;
  onClick?: () => void;
  selected?: boolean;
  disabled?: boolean;
  /** A chevron when the row opens something. */
  showChevron?: boolean;
  /** Bold title and status ink (Delete account, Sign out). */
  destructive?: boolean;
  className?: string;
  href?: string;
}

/** ContrastListTile: a row in lists, settings and menus. */
export function ListTile({ title, subtitle, leading, leadingIcon, trailing, onClick, selected, disabled, showChevron, destructive, className, href }: ListTileProps) {
  const say = useWords();
  const interactive = !!onClick || !!href;
  const lead = leadingIcon ?? (destructive ? "delete" : undefined);
  const Comp: React.ElementType = href ? "a" : onClick ? "button" : "div";
  return (
    <Comp
      href={href}
      type={onClick && !href ? "button" : undefined}
      onClick={disabled ? undefined : onClick}
      disabled={Comp === "button" ? disabled : undefined}
      aria-current={selected ? "true" : undefined}
      className={cn(
        "flex min-h-[56px] w-full items-center gap-md px-lg py-sm text-start",
        interactive && "state-layer",
        selected && "bg-surface-selected",
        disabled && "cursor-not-allowed text-text-disabled",
        className,
      )}
    >
      {leading ?? (lead && <IconBubble icon={lead} className={disabled ? "text-text-disabled" : undefined} />)}
      <span className="flex min-w-0 flex-1 flex-col">
        <span className={cn("text-label-large", (selected || destructive) && "font-bold")}>{title}</span>
        {subtitle && <span className={cn("text-body-small", disabled ? "text-text-disabled" : "text-text-secondary")}>{subtitle}</span>}
      </span>
      {trailing && <span className="shrink-0 text-body-small text-text-secondary">{trailing}</span>}
      {selected && <Icon name="check" label={say("Selected")} />}
      {showChevron && <Icon name="chevronForward" size={20} className="text-text-secondary" />}
    </Comp>
  );
}

/* ── Divider ──────────────────────────────────────────────────────────── */

/** ContrastDivider: a hairline, optionally labelled ("or"). */
export function Divider({ label, indent = 0, className }: { label?: string; indent?: number; className?: string }) {
  if (label) {
    return (
      <div role="separator" aria-label={label} className={cn("flex items-center gap-md", className)}>
        <span className="h-px flex-1 bg-border-subtle" />
        <span className="text-label-medium text-text-secondary">{label}</span>
        <span className="h-px flex-1 bg-border-subtle" />
      </div>
    );
  }
  return <hr className={cn("border-0 border-t border-border-subtle", className)} style={{ marginInlineStart: indent }} />;
}

/* ── Section header ───────────────────────────────────────────────────── */

export interface SectionHeaderProps {
  title: string;
  subtitle?: string;
  actionLabel?: string;
  onAction?: () => void;
  className?: string;
  /** Heading level for the title (h2 by default). */
  level?: 2 | 3 | 4;
}

/** ContrastSectionHeader: a title, an optional line and a trailing action; with an action the whole header is a 48px row. */
export function SectionHeader({ title, subtitle, actionLabel, onAction, className, level = 2 }: SectionHeaderProps) {
  const H = `h${level}` as "h2";
  const text = (
    <span className="flex min-w-0 flex-1 flex-col gap-xxs">
      <H className="text-title-large">{title}</H>
      {subtitle && <span className="text-body-medium text-text-secondary">{subtitle}</span>}
    </span>
  );
  if (!actionLabel) return <div className={cn("flex min-h-[48px] items-center", className)}>{text}</div>;
  return (
    <button
      type="button"
      onClick={onAction}
      aria-label={`${actionLabel}: ${title}`}
      className={cn("state-layer -mx-sm flex min-h-[48px] w-[calc(100%+16px)] items-center gap-md rounded-lg px-sm text-start", className)}
    >
      {text}
      <span className="shrink-0 text-label-large">{actionLabel}</span>
    </button>
  );
}

/* ── Icon bubble ──────────────────────────────────────────────────────── */

/** ContrastIconBubble: an icon in a neutral circle, at the start of a row. */
export function IconBubble({ icon, size = 40, iconSize = 20, className }: { icon: ContrastIconName; size?: number; iconSize?: number; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn("inline-flex shrink-0 items-center justify-center rounded-full bg-[var(--field-fill,var(--surface))] text-text-primary", className)}
      style={{ width: size, height: size }}
    >
      <Icon name={icon} size={iconSize} />
    </span>
  );
}

/* ── Accordion ────────────────────────────────────────────────────────── */

export interface AccordionProps {
  title: string;
  /** What it reveals. */
  children: React.ReactNode;
  /** A line under the title that says what is inside. */
  summary?: string;
  /** Before the chevron: a count, a tag. */
  trailing?: React.ReactNode;
  initiallyOpen?: boolean;
  /** No card of its own, for sections inside a card. */
  flat?: boolean;
  onOpenChange?: (v: boolean) => void;
  className?: string;
}

/** ContrastAccordion: a section that opens in place. */
export function Accordion({ title, children, summary, trailing, initiallyOpen = false, flat, onOpenChange, className }: AccordionProps) {
  const [open, setOpen] = React.useState(initiallyOpen);
  const id = React.useId();
  return (
    <section className={cn(!flat && "on-surface overflow-hidden rounded-card border border-border-subtle bg-surface", "text-text-primary", className)}>
      <button
        type="button"
        aria-expanded={open}
        aria-controls={id}
        onClick={() => {
          setOpen(!open);
          onOpenChange?.(!open);
        }}
        className={cn("state-layer flex min-h-[48px] w-full items-center gap-sm py-md text-start", flat ? "rounded-menu" : "rounded-card px-lg focus-visible:outline-offset-[-2px]")}
      >
        <span className="flex min-w-0 flex-1 flex-col">
          <span className={flat ? "text-label-large" : "text-title-medium font-bold"}>{title}</span>
          {summary && <span className="truncate text-body-small text-text-secondary">{summary}</span>}
        </span>
        {trailing}
        <Icon name="expand" size={20} className={cn("text-text-secondary transition-transform duration-fast", open && "rotate-180")} />
      </button>
      <div id={id} className={cn("grid transition-[grid-template-rows] duration-normal ease-standard", open ? "grid-rows-[1fr]" : "grid-rows-[0fr]")}>
        <div className="min-h-0 overflow-hidden" inert={!open}>
          <div className={cn("pb-lg text-body-medium", !flat && "px-lg")}>{children}</div>
        </div>
      </div>
    </section>
  );
}
