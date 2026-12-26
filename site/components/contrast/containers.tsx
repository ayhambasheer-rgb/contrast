"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";

/* ── Card ─────────────────────────────────────────────────────────────── */

export interface CardProps extends Omit<React.HTMLAttributes<HTMLElement>, "onClick"> {
  /** outlined: white with a hairline (default). filled: the muted surface; fields inside flip to white. */
  variant?: "outlined" | "filled";
  /** Makes the whole card one target. */
  onClick?: () => void;
  /** 2px rim drawn over the content (the layout never shifts). */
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
        "relative block w-full overflow-hidden rounded-card border border-border-subtle text-start text-text-primary",
        variant === "filled" ? "bg-surface-muted [--field-fill:var(--surface)]" : "bg-surface",
        onClick && "state-layer",
        className,
      )}
      {...rest}
    >
      {media && <div className="overflow-hidden">{media}</div>}
      <div className={pad[padding]}>{children}</div>
      {selected && <span aria-hidden className="pointer-events-none absolute inset-0 rounded-card border-2 border-border-selected" />}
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
  const interactive = !!onClick || !!href;
  const Comp: React.ElementType = href ? "a" : onClick ? "button" : "div";
  return (
    <Comp
      href={href}
      type={onClick && !href ? "button" : undefined}
      onClick={disabled ? undefined : onClick}
      disabled={Comp === "button" ? disabled : undefined}
      aria-current={selected ? "true" : undefined}
      className={cn(
        "flex min-h-[56px] w-full items-center gap-lg px-lg py-md text-start",
        interactive && "state-layer",
        selected && "bg-surface-muted",
        disabled && "cursor-not-allowed text-text-disabled",
        className,
      )}
    >
      {leading ?? (leadingIcon && <Icon name={leadingIcon} className={disabled ? "text-text-disabled" : destructive ? "text-status" : "text-text-primary"} />)}
      <span className="flex min-w-0 flex-1 flex-col gap-xxs">
        <span className={cn("text-body-large", (selected || destructive) && "font-semibold", destructive && "text-status")}>{title}</span>
        {subtitle && <span className={cn("text-body-medium", disabled ? "text-text-disabled" : "text-text-secondary")}>{subtitle}</span>}
      </span>
      {trailing && <span className="shrink-0 text-body-medium text-text-secondary">{trailing}</span>}
      {selected && <Icon name="check" aria-label="Selected" />}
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
      <H className="text-title-medium">{title}</H>
      {subtitle && <span className="text-body-medium text-text-secondary">{subtitle}</span>}
    </span>
  );
  if (!actionLabel) return <div className={cn("flex min-h-[48px] items-center", className)}>{text}</div>;
  return (
    <button
      type="button"
      onClick={onAction}
      aria-label={`${title}, ${actionLabel}`}
      className={cn("state-layer -mx-sm flex min-h-[48px] w-[calc(100%+16px)] items-center gap-md rounded-lg px-sm text-start", className)}
    >
      {text}
      <span className="inline-flex shrink-0 items-center gap-xxs text-label-large">
        {actionLabel}
        <Icon name="chevronForward" size={16} />
      </span>
    </button>
  );
}
