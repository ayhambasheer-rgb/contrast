"use client";

import * as React from "react";
import { Slot } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { Spinner } from "./spinner";
import { Tooltip } from "./tooltip";

export type ButtonVariant = "primary" | "secondary" | "tertiary" | "destructive";
export type ButtonSize = "small" | "medium" | "large";

const sizeClass: Record<ButtonSize, string> = {
  small: "min-h-[36px] px-lg text-label-medium hit-target",
  medium: "min-h-[48px] px-xl text-label-large",
  large: "min-h-[56px] px-xl text-label-large",
};

const variantClass: Record<ButtonVariant, string> = {
  primary:
    "bg-action text-on-action disabled:bg-action-disabled disabled:text-on-action-disabled aria-disabled:bg-action-disabled aria-disabled:text-on-action-disabled",
  secondary:
    "border border-text-primary text-text-primary disabled:border-border-disabled disabled:text-text-disabled",
  tertiary: "!px-md text-text-primary underline underline-offset-[3px] disabled:text-text-disabled",
  destructive:
    "border-2 border-status text-text-primary font-bold disabled:border-border-disabled disabled:text-text-disabled",
};

export interface ButtonProps extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, "children"> {
  /** The visible label: a short verb phrase in sentence case. */
  label: string;
  /** Emphasis: one primary per view. Destructive is never the filled pill. */
  variant?: ButtonVariant;
  /** 36 (small, 48 hit area), 48 (medium, default) or 56 (large). */
  size?: ButtonSize;
  /** Optional leading icon. Destructive defaults to `delete`. */
  icon?: ContrastIconName;
  /** Optional trailing icon (e.g. `forward` on Continue). */
  trailingIcon?: ContrastIconName;
  /** Shows a spinner and ignores taps while work is in progress. */
  loading?: boolean;
  /** Stretches to the full available width. */
  expand?: boolean;
  /** Overrides what screen readers announce (defaults to the label). */
  semanticLabel?: string;
  /** Render as the child element (e.g. a link) with button styling. */
  asChild?: boolean;
  children?: React.ReactNode;
}

/** ContrastButton: a labelled action — a pill. */
export const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  {
    label,
    variant = "primary",
    size = "medium",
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
  const lead = icon ?? (variant === "destructive" ? "delete" : undefined);
  const Comp = asChild ? Slot.Root : "button";
  const inner = (
    <>
      {loading ? (
        <Spinner size={20} decorative />
      ) : lead ? (
        <Icon name={lead} size={20} />
      ) : null}
      <span className="line-clamp-2 text-center">{label}</span>
      {trailingIcon && <Icon name={trailingIcon} size={20} />}
    </>
  );
  return (
    <Comp
      ref={ref}
      type={asChild ? undefined : "button"}
      disabled={asChild ? undefined : disabled}
      aria-disabled={asChild && disabled ? true : undefined}
      aria-busy={loading || undefined}
      aria-label={semanticLabel ?? (loading ? `${label}, loading` : undefined)}
      onClick={loading ? undefined : onClick}
      className={cn(
        "state-layer inline-flex min-w-[48px] select-none items-center justify-center gap-sm rounded-control py-xs",
        "transition-[background-color,border-color,color] duration-fast ease-standard disabled:cursor-not-allowed",
        sizeClass[size],
        variantClass[variant],
        variant === "destructive" && size !== "small" && "text-label-large font-bold",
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

export type IconButtonVariant = "standard" | "filled" | "outlined" | "surface";

export interface IconButtonProps extends Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, "children"> {
  /** The icon, named by meaning. */
  icon: ContrastIconName;
  /** Required: announced and shown as the tooltip. */
  semanticLabel: string;
  /** standard (bare), filled (black disc), outlined (ring), surface (40px white disc for bars and media). */
  variant?: IconButtonVariant;
  /** For toggles: the pressed state (filled icon + aria-pressed). */
  selected?: boolean;
  /** The icon shown while selected (defaults to the filled form). */
  selectedIcon?: ContrastIconName;
  /** Hide the tooltip (when a visible label already names it). */
  noTooltip?: boolean;
}

const iconVariant: Record<IconButtonVariant, string> = {
  standard: "size-[48px] text-text-primary disabled:text-text-disabled",
  filled:
    "size-[48px] bg-action text-on-action disabled:bg-action-disabled disabled:text-on-action-disabled",
  outlined: "size-[48px] border border-border-strong text-text-primary disabled:border-border-disabled disabled:text-text-disabled",
  surface:
    "size-[40px] m-[4px] hit-target border border-border-subtle bg-surface text-text-primary disabled:text-text-disabled",
};

/** ContrastIconButton: a well-known icon-only action or toggle — a circle. */
export const IconButton = React.forwardRef<HTMLButtonElement, IconButtonProps>(function IconButton(
  { icon, semanticLabel, variant = "standard", selected, selectedIcon, noTooltip, className, ...rest },
  ref,
) {
  const btn = (
    <button
      ref={ref}
      type="button"
      aria-label={semanticLabel}
      aria-pressed={selected === undefined ? undefined : selected}
      className={cn(
        "state-layer inline-flex shrink-0 items-center justify-center rounded-full transition-colors duration-fast disabled:cursor-not-allowed",
        iconVariant[variant],
        className,
      )}
      {...rest}
    >
      <Icon name={selected && selectedIcon ? selectedIcon : icon} filled={selected && !selectedIcon} size={24} />
    </button>
  );
  if (noTooltip || rest.disabled) return btn;
  return <Tooltip message={semanticLabel}>{btn}</Tooltip>;
});
