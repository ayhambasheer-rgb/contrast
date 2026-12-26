import * as React from "react";
import { HugeiconsIcon } from "@hugeicons/react";
import { contrastIcons, type ContrastIconName, type IconSvg } from "@/lib/generated/icons";
import { cn } from "@/lib/utils";

export type { ContrastIconName };
export { contrastIcons };

const filledCache = new WeakMap<IconSvg, IconSvg>();
/** The solid form of a closed stroke glyph: the outline, filled. */
function filledOf(svg: IconSvg): IconSvg {
  let f = filledCache.get(svg);
  if (!f) {
    f = svg.map(([tag, attrs]) => [tag, { ...attrs, fill: "currentColor" }]) as unknown as IconSvg;
    filledCache.set(svg, f);
  }
  return f;
}

/** The stroke Contrast draws at `size`, in viewBox units (ContrastIcon.strokeFor). */
export function strokeFor(size: number) {
  const rendered = 1.5 * (0.5 + 0.5 * (size / 24));
  return (rendered * 24) / size;
}

export interface IconProps extends Omit<React.SVGProps<SVGSVGElement>, "ref" | "name" | "strokeWidth"> {
  /** A ContrastIcons name (semantic, not shape). */
  name: ContrastIconName;
  /** 16, 20, 24 (default), 32 or 48 — the ContrastSize icon steps. */
  size?: number;
  /** Announced as an image when set; otherwise the icon is decorative. */
  label?: string;
  /** Draw the solid form (selected favourite / bookmark / star). */
  filled?: boolean;
  /** Overrides the token stroke (viewBox units). */
  strokeWidth?: number;
}

/**
 * ContrastIcon: a Hugeicons stroke-rounded glyph at a token size, with the
 * one Contrast stroke weight and RTL mirroring for directional icons.
 */
export function Icon({ name, size = 24, label, filled, strokeWidth, className, ...rest }: IconProps) {
  const entry = contrastIcons[name];
  const svg = filled || entry.filled ? filledOf(entry.svg) : entry.svg;
  return (
    <HugeiconsIcon
      icon={svg}
      size={size}
      strokeWidth={strokeWidth ?? strokeFor(size)}
      className={cn("shrink-0", entry.directional && "rtl:-scale-x-100", className)}
      aria-hidden={label ? undefined : true}
      role={label ? "img" : undefined}
      aria-label={label}
      focusable="false"
      {...rest}
    />
  );
}

export type ContrastStatus = "info" | "success" | "warning" | "error";

/** ContrastStatus: four distinct icon silhouettes and a spoken prefix. */
export const statusMeta: Record<ContrastStatus, { icon: ContrastIconName; label: string; strong: boolean }> = {
  info: { icon: "info", label: "Info", strong: false },
  success: { icon: "success", label: "Success", strong: false },
  warning: { icon: "warning", label: "Warning", strong: true },
  error: { icon: "error", label: "Error", strong: true },
};
