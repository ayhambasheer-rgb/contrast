"use client";

import * as React from "react";
import { Slot } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { Spinner } from "./spinner";
import { Tooltip } from "./tooltip";
import { useWords } from "./scope";

export type ButtonVariant = "primary" | "secondary" | "outlined" | "tertiary" | "destructive";
export type ButtonSize = "small" | "medium" | "large";

const sizeClass: Record<ButtonSize, string> = {
  small: "min-h-[40px] px-lg text-label-large hit-target",
  medium: "min-h-[48px] px-xl text-label-large",
  large: "min-h-[56px] px-xl text-title-medium font-bold",
};

/** The quiet fill: white with a hairline on the canvas, grey on a card or sheet. */
const quietFill = "bg-[var(--field-fill,var(--surface))]";

const variantClass: Record<ButtonVariant, string> = {
  primary:
    "bg-action text-on-action disabled:bg-action-disabled disabled:text-on-action-disabled aria-disabled:bg-action-disabled aria-disabled:text-on-action-disabled",
  secondary: cn(
    quietFill,
    "border border-border-control text-text-primary disabled:border-transparent disabled:bg-action-disabled disabled:text-on-action-disabled",
  ),
  outlined: "border border-border-strong bg-surface text-text-primary disabled:border-border-disabled disabled:text-text-disabled",
  tertiary: "!px-md text-text-primary disabled:text-text-disabled",
  destructive: cn(quietFill, "border-2 border-status text-text-primary font-bold disabled:border-border-disabled disabled:text-text-disabled"),
};

export interface ButtonProps extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, "children"> {
  /** The visible label: a short verb phrase in sentence case. */
  label: string;
  /** Emphasis: one primary per view. Destructive is never the filled pill. */
  variant?: ButtonVariant;
  /** 40 (small, 48 hit area), 48 (medium) or 56 (large). The primary is large by default, the rest medium. */
  size?: ButtonSize;
  /** Optional leading icon. Destructive defaults to `delete`. */
  icon?: ContrastIconName;
  /** Optional trailing icon (e.g. `forward` on Continue). */
  trailingIcon?: ContrastIconName;
  /** Shows a spinner in place of the label, at the same width, and ignores taps. */
  loading?: boolean;
  /** Stretches to the full available width. */
  expand?: boolean;
  /** Overrides what screen readers announce (defaults to the label). */
  semanticLabel?: string;
  /** Render as the child element (e.g. a link) with button styling. */
  asChild?: boolean;
  children?: React.ReactNode;
}

/** ContrastButton: a labelled action — a pill that rounds off while pressed. */
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  {
    label,
    variant = "primary",
    size = variant === "primary" ? "large" : "medium",
    icon,
    trailingIcon,
    loading,
    expand,
    semanticLabel,
    className,
    disabled,
    asChild,
    onClick,
    children,
    ...rest
  },
  ref,
) {
  const say = useWords();
  const lead = icon ?? (variant === "destructive" ? "delete" : undefined);
  const glyph = size === "large" ? 24 : 18;
  const Comp = asChild ? Slot.Root : "button";
  const inner = (
    <>
      <span className={cn("inline-flex min-w-0 items-center justify-center gap-sm", loading && "opacity-0")}>
        {lead && <Icon name={lead} size={glyph} />}
        <span className="line-clamp-2 text-center">{label}</span>
        {trailingIcon && <Icon name={trailingIcon} size={glyph} />}
      </span>
      {loading && <Spinner size={glyph} decorative className="absolute" />}
    </>
  );
  return (
    <Comp
      ref={ref}
      type={asChild ? undefined : "button"}
      disabled={asChild ? undefined : disabled}
      aria-disabled={asChild && disabled ? true : undefined}
      aria-busy={loading || undefined}
      aria-label={semanticLabel ?? (loading ? say("{label}, loading", { label }) : undefined)}
      onClick={loading ? undefined : onClick}
      className={cn(
        "state-layer inline-flex min-w-[48px] select-none items-center justify-center gap-sm rounded-control py-xs",
        "transition-[background-color,border-color,border-radius,color] duration-fast ease-standard disabled:cursor-not-allowed",
        variant !== "tertiary" && "press-morph",
        sizeClass[size],
        variantClass[variant],
        expand ? "flex w-full" : "w-fit",
        loading && "pointer-events-none",
        className,
      )}
      {...rest}
    >
      {asChild ? children : inner}
    </Comp>
  );
});

export type IconButtonVariant = "standard" | "tonal" | "filled" | "outlined" | "surface";

export interface IconButtonProps extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, "children"> {
  /** The icon, named by meaning. */
  icon: ContrastIconName;
  /** Required: announced and shown as the tooltip. */
  semanticLabel: string;
  /** standard (bare), tonal (the quiet fill: grey on a card, white on the canvas), filled (black disc), outlined (ring), surface (white disc for bars and media). */
  variant?: IconButtonVariant;
  /** For toggles: the pressed state (filled icon + aria-pressed). */
  selected?: boolean;
  /** The icon shown while selected (defaults to the filled form). */
  selectedIcon?: ContrastIconName;
  /** A count on the disc's rim; hidden at 0, "9+" above 9. Say it in the label too. */
  badge?: number;
  /** Lifts the disc one step, so it holds on any photo. */
  onImage?: boolean;
  /** A 36px disc for tight rows; the target stays 48px. */
  compact?: boolean;
  /** Hide the tooltip (when a visible label already names it). */
  noTooltip?: boolean;
}

const iconVariant: Record<IconButtonVariant, string> = {
  standard: "text-text-primary disabled:text-text-disabled",
  tonal: cn(quietFill, "text-text-primary disabled:text-text-disabled"),
  filled: "bg-action text-on-action disabled:bg-action-disabled disabled:text-on-action-disabled",
  outlined: "border border-border-strong text-text-primary disabled:border-border-disabled disabled:text-text-disabled",
  surface: "border border-border-control bg-surface text-text-primary disabled:text-text-disabled",
};

/** ContrastIconButton: a well-known icon-only action or toggle — a 40px disc in a 48px target. */
export const IconButton = React.forwardRef<HTMLButtonElement, IconButtonProps>(function IconButton(
  { icon, semanticLabel, variant = "standard", selected, selectedIcon, badge = 0, onImage, compact, noTooltip, className, ...rest },
  ref,
) {
  const btn = (
    <button
      ref={ref}
      type="button"
      aria-label={semanticLabel}
      aria-pressed={selected === undefined ? undefined : selected}
      className={cn(
        "state-layer hit-target inline-flex shrink-0 items-center justify-center rounded-full transition-colors duration-fast disabled:cursor-not-allowed",
        compact ? "m-[6px] size-[36px]" : "m-[4px] size-[40px]",
        iconVariant[variant],
        onImage && "border-transparent shadow-floating",
        className,
      )}
      {...rest}
    >
      <Icon name={selected && selectedIcon ? selectedIcon : icon} filled={selected && !selectedIcon} size={compact || variant === "outlined" ? 20 : 24} />
      {badge > 0 && (
        <span
          aria-hidden
          className="tabular absolute -end-[2px] -top-[2px] inline-flex h-[16px] min-w-[16px] items-center justify-center rounded-full bg-selected px-xs text-label-small font-bold text-on-selected"
        >
          {badge > 9 ? "9+" : badge}
        </span>
      )}
    </button>
  );
  if (noTooltip || rest.disabled) return btn;
  return <Tooltip message={semanticLabel}>{btn}</Tooltip>;
});

export interface FavoriteButtonProps {
  selected: boolean;
  onSelectedChange?: (v: boolean) => void;
  /** Whether it sits on a photo. */
  onImage?: boolean;
  addLabel?: string;
  removeLabel?: string;
  className?: string;
}

/** ContrastFavoriteButton: save to favourites; the heart fills when it is on. */
export function FavoriteButton({ selected, onSelectedChange, onImage, addLabel = "Add to favourites", removeLabel = "Remove from favourites", className }: FavoriteButtonProps) {
  const say = useWords();
  return (
    <IconButton
      icon="favorite"
      selectedIcon="favoriteFilled"
      selected={selected}
      semanticLabel={say(selected ? removeLabel : addLabel)}
      variant="surface"
      onImage={onImage}
      noTooltip={onImage}
      disabled={!onSelectedChange}
      onClick={() => onSelectedChange?.(!selected)}
      className={className}
    />
  );
}
