import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, statusMeta, type ContrastIconName, type ContrastStatus } from "./icon";

/* ── Badge ────────────────────────────────────────────────────────────── */

export interface BadgeProps {
  /** The icon or avatar it decorates. */
  children: React.ReactNode;
  /** A count (capped at `max` as "99+"), or omit for an 8px dot. */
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
            "absolute flex items-center justify-center rounded-full bg-selected text-on-selected ring-2 ring-canvas",
            count === undefined ? "end-[2px] top-[2px] size-[8px]" : "-end-[8px] -top-[6px] h-[20px] min-w-[20px] px-[6px] text-label-small tabular",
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
  /** neutral (muted fill), outline (hairline) or strong (solid). */
  variant?: "neutral" | "outline" | "strong";
  /** Leads with the status icon; an error tag draws a 2px outline. */
  status?: ContrastStatus;
  icon?: ContrastIconName;
  className?: string;
}

/** ContrastTag: a small static pill for metadata and status. */
export function Tag({ label, variant = "neutral", status, icon, className }: TagProps) {
  const lead = status ? statusMeta[status].icon : icon;
  return (
    <span
      className={cn(
        "inline-flex h-[24px] w-fit items-center gap-xs whitespace-nowrap rounded-control px-sm text-label-small",
        variant === "neutral" && "bg-surface-muted text-text-primary",
        variant === "outline" && "border border-border-strong text-text-primary",
        variant === "strong" && "bg-selected text-on-selected",
        status === "error" && "border-2 border-status bg-transparent text-text-primary",
        status === "warning" && variant !== "strong" && "border-2 border-status",
        lead && "ps-[6px]",
        className,
      )}
    >
      {lead && <Icon name={lead} size={16} />}
      {status && <span className="sr-only">{statusMeta[status].label}: </span>}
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
  /** 24, 32, 40 (default) or 56. */
  size?: number;
  className?: string;
  decorative?: boolean;
}

/** ContrastAvatar: a photo or initials on a muted circle with a hairline. */
export function Avatar({ name, image, size = 40, className, decorative }: AvatarProps) {
  const fs = size <= 24 ? 10 : size <= 32 ? 12 : size <= 40 ? 15 : 20;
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
export function AvatarGroup({ names, max = 4, size = 32, className }: { names: string[]; max?: number; size?: number; className?: string }) {
  const shown = names.slice(0, names.length > max ? max - 1 : max);
  const rest = names.length - shown.length;
  return (
    <span role="img" aria-label={names.length > max ? `${shown.join(", ")} and ${rest} more` : names.join(", ")} className={cn("inline-flex", className)}>
      {shown.map((n, i) => (
        <span key={n + i} className="rounded-full ring-2 ring-canvas" style={{ marginInlineStart: i ? -size / 4 : 0 }}>
          <Avatar name={n} size={size} decorative />
        </span>
      ))}
      {rest > 0 && (
        <span
          aria-hidden
          className="tabular inline-flex items-center justify-center rounded-full bg-selected text-label-small text-on-selected ring-2 ring-canvas"
          style={{ width: size, height: size, marginInlineStart: -size / 4 }}
        >
          +{rest}
        </span>
      )}
    </span>
  );
}
