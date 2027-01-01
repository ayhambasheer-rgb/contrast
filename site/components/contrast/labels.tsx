"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, statusMeta, type ContrastIconName, type ContrastStatus } from "./icon";
import { useWords } from "./scope";

/* ── Badge ────────────────────────────────────────────────────────────── */

export interface BadgeProps {
  /** The icon or avatar it decorates. */
  children: React.ReactNode;
  /** A count (capped at `max` as "99+"), or omit for a 6px dot. */
  count?: number;
  max?: number;
  show?: boolean;
  /** What screen readers hear ("3 unread messages"). */
  semanticLabel: string;
  className?: string;
}

export function badgeCount(count: number, max = 99) {
  return count > max ? `${max}+` : String(count);
}

/** ContrastBadge: a count or dot on an icon or avatar. */
export function Badge({ children, count, max = 99, show = true, semanticLabel, className }: BadgeProps) {
  return (
    <span className={cn("relative inline-flex", className)}>
      {children}
      {show && (
        <span
          className={cn(
            "absolute flex items-center justify-center rounded-full bg-selected text-on-selected",
            count === undefined ? "end-[2px] top-[2px] size-[6px]" : "-end-[8px] -top-[6px] h-[16px] min-w-[16px] px-xs text-label-small font-bold tabular",
          )}
        >
          {count !== undefined && <span aria-hidden>{badgeCount(count, max)}</span>}
          <span className="sr-only">{semanticLabel}</span>
        </span>
      )}
    </span>
  );
}

/* ── Tag ──────────────────────────────────────────────────────────────── */

export interface TagProps {
  label: string;
  /** neutral (white, hairline), outline (ink rim) or strong (solid). */
  variant?: "neutral" | "outline" | "strong";
  /** Leads with the status icon; an error tag draws a 2px outline. */
  status?: ContrastStatus;
  icon?: ContrastIconName;
  /** A small dot before the label: happening now. */
  dot?: boolean;
  className?: string;
}

/** ContrastTag: a small static pill for metadata and status. */
export function Tag({ label, variant = "neutral", status, icon, dot, className }: TagProps) {
  const say = useWords();
  const lead = status ? statusMeta[status].icon : icon;
  return (
    <span
      className={cn(
        "inline-flex min-h-[24px] w-fit items-center gap-xs whitespace-nowrap rounded-control px-md text-label-medium",
        variant === "neutral" && "border border-border-subtle bg-surface text-text-primary",
        variant === "outline" && "border border-border-selected bg-surface text-text-primary",
        variant === "strong" && "bg-selected text-on-selected",
        status === "error" && "border-2 border-status bg-surface text-text-primary",
        status === "warning" && variant !== "strong" && "border-2 border-status",
        className,
      )}
    >
      {lead ? <Icon name={lead} size={16} /> : dot ? <span aria-hidden className="size-[6px] rounded-full bg-current" /> : null}
      {status && <span className="sr-only">{say(statusMeta[status].label)}: </span>}
      {label}
    </span>
  );
}

/* ── Avatar ───────────────────────────────────────────────────────────── */

export function initialsOf(name: string) {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return "";
  const a = [...parts[0]][0] ?? "";
  const b = parts.length > 1 ? [...parts[parts.length - 1]][0] ?? "" : "";
  return (a + b).toUpperCase();
}

export interface AvatarProps {
  /** Always announced; initials when there is no image. */
  name: string;
  image?: string;
  /** 28, 32, 48 (default), 56, 72 or 80. */
  size?: number;
  className?: string;
  decorative?: boolean;
}

/** ContrastAvatar: a photo or initials on a muted circle with a hairline. */
export function Avatar({ name, image, size = 48, className, decorative }: AvatarProps) {
  const fs = size <= 28 ? 11 : size <= 32 ? 12 : size <= 48 ? 14 : size <= 56 ? 16 : 22;
  return (
    <span
      role={decorative ? undefined : "img"}
      aria-label={decorative ? undefined : name}
      aria-hidden={decorative || undefined}
      className={cn(
        "inline-flex shrink-0 items-center justify-center overflow-hidden rounded-full border border-border-subtle bg-surface-muted font-semibold text-text-primary",
        className,
      )}
      style={{ width: size, height: size, fontSize: fs, lineHeight: 1.4 }}
    >
      {image ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img src={image} alt="" className="size-full object-cover grayscale" />
      ) : (
        <span aria-hidden>{initialsOf(name)}</span>
      )}
    </span>
  );
}

/** ContrastAvatarGroup: overlapping avatars with "+n". */
export function AvatarGroup({ names, max = 3, size = 32, className }: { names: string[]; max?: number; size?: number; className?: string }) {
  const say = useWords();
  const shown = names.slice(0, max);
  const rest = names.length - shown.length;
  return (
    <span role="img" aria-label={names.length > max ? say("{names} and {n} more", { names: shown.join(", "), n: rest }) : names.join(", ")} className={cn("inline-flex", className)}>
      {shown.map((n, i) => (
        <span key={n + i} className="rounded-full ring-2 ring-surface" style={{ marginInlineStart: i ? size * -0.2 : 0 }}>
          <Avatar name={n} size={size} decorative />
        </span>
      ))}
      {rest > 0 && (
        <span
          aria-hidden
          className="tabular inline-flex items-center justify-center rounded-full bg-surface-muted text-label-medium text-text-primary ring-2 ring-surface"
          style={{ width: size, height: size, marginInlineStart: size * -0.2 }}
        >
          +{rest}
        </span>
      )}
    </span>
  );
}
