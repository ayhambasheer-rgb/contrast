"use client";

import * as React from "react";
import { Checkbox as CB, RadioGroup as RG, Switch as SW, Slider as SL } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { FieldError } from "./inputs";

/* ── Checkbox ─────────────────────────────────────────────────────────── */

export interface CheckboxProps {
  label: string;
  /** true, false, or "indeterminate" (with tristate). */
  checked?: boolean | "indeterminate";
  defaultChecked?: boolean | "indeterminate";
  onCheckedChange?: (v: boolean | "indeterminate") => void;
  description?: string;
  error?: string;
  disabled?: boolean;
  className?: string;
}

/** ContrastCheckbox: the whole 48px row is the target; the box is 20px. */
export function Checkbox({ label, checked, defaultChecked, onCheckedChange, description, error, disabled, className }: CheckboxProps) {
  const id = React.useId();
  return (
    <div className={cn("flex flex-col", className)}>
      <label
        htmlFor={id}
        className={cn(
          "group flex min-h-[48px] items-start gap-md py-md",
          disabled ? "cursor-not-allowed text-text-disabled" : "cursor-pointer",
        )}
      >
        <CB.Root
          id={id}
          checked={checked}
          defaultChecked={defaultChecked}
          onCheckedChange={onCheckedChange}
          disabled={disabled}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? `${id}-e` : description ? `${id}-d` : undefined}
          className={cn(
            "mt-[2px] inline-flex size-[20px] shrink-0 items-center justify-center rounded-sm border-2 border-border-strong bg-transparent",
            "transition-colors duration-fast data-[state=checked]:border-selected data-[state=checked]:bg-selected data-[state=checked]:text-on-selected",
            "data-[state=indeterminate]:border-selected data-[state=indeterminate]:bg-selected data-[state=indeterminate]:text-on-selected",
            "disabled:border-border-disabled disabled:data-[state=checked]:border-action-disabled disabled:data-[state=checked]:bg-action-disabled disabled:data-[state=checked]:text-on-action-disabled",
            error && "border-status",
          )}
        >
          <CB.Indicator>
            {checked === "indeterminate" ? (
              <Icon name="remove" size={16} />
            ) : (
              <Icon name="check" size={16} strokeWidth={2.5} />
            )}
          </CB.Indicator>
        </CB.Root>
        <span className="flex flex-col gap-xxs">
          <span className={cn("text-body-large", disabled && "text-text-disabled")}>{label}</span>
          {description && (
            <span id={`${id}-d`} className={cn("text-body-medium", disabled ? "text-text-disabled" : "text-text-secondary")}>
              {description}
            </span>
          )}
        </span>
      </label>
      {error && <FieldError id={`${id}-e`} message={error} className="ps-[32px]" />}
    </div>
  );
}

/* ── Radio group ──────────────────────────────────────────────────────── */

/** ContrastOption: one choice in a radio group or segmented control. */
export interface Option<T extends string = string> {
  value: T;
  label: string;
  description?: string;
  icon?: ContrastIconName;
  disabled?: boolean;
}

export interface RadioGroupProps<T extends string> {
  options: Option<T>[];
  value?: T;
  defaultValue?: T;
  onValueChange?: (v: T) => void;
  /** The group's visible label. */
  label?: string;
  className?: string;
}

/** ContrastRadioGroup: exactly one of 2–6 visible options. */
export function RadioGroup<T extends string>({ options, value, defaultValue, onValueChange, label, className }: RadioGroupProps<T>) {
  const id = React.useId();
  return (
    <div className={cn("flex flex-col gap-xs", className)}>
      {label && (
        <span id={`${id}-l`} className="text-title-small">
          {label}
        </span>
      )}
      <RG.Root
        aria-labelledby={label ? `${id}-l` : undefined}
        value={value}
        defaultValue={defaultValue}
        onValueChange={(v) => onValueChange?.(v as T)}
        className="flex flex-col"
      >
        {options.map((o) => (
          <label
            key={o.value}
            htmlFor={`${id}-${o.value}`}
            className={cn("flex min-h-[48px] items-start gap-md py-md", o.disabled ? "cursor-not-allowed text-text-disabled" : "cursor-pointer")}
          >
            <RG.Item
              id={`${id}-${o.value}`}
              value={o.value}
              disabled={o.disabled}
              className={cn(
                "mt-[2px] inline-flex size-[20px] shrink-0 items-center justify-center rounded-full border-2 border-border-strong",
                "transition-colors duration-fast data-[state=checked]:border-selected disabled:border-border-disabled",
              )}
            >
              <RG.Indicator className="size-[10px] rounded-full bg-selected" />
            </RG.Item>
            <span className="flex flex-col gap-xxs">
              <span className="text-body-large">{o.label}</span>
              {o.description && <span className={cn("text-body-medium", o.disabled ? "text-text-disabled" : "text-text-secondary")}>{o.description}</span>}
            </span>
          </label>
        ))}
      </RG.Root>
    </div>
  );
}

/* ── Switch ───────────────────────────────────────────────────────────── */

export interface SwitchProps {
  label: string;
  checked?: boolean;
  defaultChecked?: boolean;
  onCheckedChange?: (v: boolean) => void;
  description?: string;
  disabled?: boolean;
  className?: string;
}

/** ContrastSwitch: a 52×32 pill track; on carries a check in the thumb. */
export function Switch({ label, checked, defaultChecked, onCheckedChange, description, disabled, className }: SwitchProps) {
  const id = React.useId();
  return (
    <label
      htmlFor={id}
      className={cn("flex min-h-[48px] items-center gap-lg py-sm", disabled ? "cursor-not-allowed" : "cursor-pointer", className)}
    >
      <span className="flex flex-1 flex-col gap-xxs">
        <span className={cn("text-body-large", disabled && "text-text-disabled")}>{label}</span>
        {description && <span className={cn("text-body-medium", disabled ? "text-text-disabled" : "text-text-secondary")}>{description}</span>}
      </span>
      <SW.Root
        id={id}
        checked={checked}
        defaultChecked={defaultChecked}
        onCheckedChange={onCheckedChange}
        disabled={disabled}
        className={cn(
          "group relative inline-flex h-[32px] w-[52px] shrink-0 items-center rounded-full border-2 border-border-strong bg-surface p-[2px]",
          "transition-colors duration-normal ease-standard",
          "data-[state=checked]:border-selected data-[state=checked]:bg-selected",
          "disabled:border-border-disabled disabled:data-[state=checked]:border-action-disabled disabled:data-[state=checked]:bg-action-disabled",
        )}
      >
        <SW.Thumb
          className={cn(
            "flex size-[16px] items-center justify-center rounded-full bg-border-strong text-selected",
            "ms-[4px] transition-[margin,width,height,background-color] duration-normal ease-standard",
            "data-[state=checked]:ms-[20px] data-[state=checked]:size-[24px] data-[state=checked]:bg-on-selected",
            "group-disabled:bg-border-disabled group-disabled:data-[state=checked]:bg-on-action-disabled group-disabled:text-action-disabled",
          )}
        >
          <Icon name="check" size={16} className="hidden group-data-[state=checked]:block" />
        </SW.Thumb>
      </SW.Root>
    </label>
  );
}

/* ── Chip ─────────────────────────────────────────────────────────────── */

export type ChipKind = "filter" | "choice" | "input";

export interface ChipProps {
  label: string;
  /** filter (toggle, check when on), choice (one of a set), input (an entered value with remove). */
  kind?: ChipKind;
  selected?: boolean;
  onSelectedChange?: (v: boolean) => void;
  /** Input chips: removes the value. */
  onDelete?: () => void;
  icon?: ContrastIconName;
  disabled?: boolean;
  className?: string;
}

/** ContrastChip: a 36px pill (48px target) for filters, choices and entered values. */
export function Chip({ label, kind = "filter", selected = false, onSelectedChange, onDelete, icon, disabled, className }: ChipProps) {
  const base = cn(
    "inline-flex min-h-[36px] items-center gap-sm rounded-control border text-label-medium transition-colors duration-normal ease-standard",
    disabled
      ? "cursor-not-allowed border-border-disabled bg-action-disabled text-text-disabled"
      : selected
        ? "border-selected bg-selected text-on-selected"
        : "border-border-strong bg-surface text-text-primary",
    className,
  );
  if (kind === "input") {
    return (
      <span className={cn(base, "ps-md pe-xxs")}>
        {icon && <Icon name={icon} size={18} />}
        <span>{label}</span>
        <button
          type="button"
          disabled={disabled}
          onClick={onDelete}
          aria-label={`Remove ${label}`}
          className="state-layer hit-target inline-flex size-[32px] items-center justify-center rounded-full disabled:cursor-not-allowed"
        >
          <Icon name="close" size={18} />
        </button>
      </span>
    );
  }
  return (
    <button
      type="button"
      role={kind === "choice" ? "radio" : undefined}
      aria-checked={kind === "choice" ? selected : undefined}
      aria-pressed={kind === "filter" ? selected : undefined}
      disabled={disabled}
      onClick={() => onSelectedChange?.(!selected)}
      className={cn(base, "state-layer hit-target px-md", (selected || icon) && "ps-sm")}
    >
      {selected ? <Icon name="check" size={18} /> : icon ? <Icon name={icon} size={18} /> : null}
      <span>{label}</span>
    </button>
  );
}

/* ── Segmented control ────────────────────────────────────────────────── */

export interface SegmentedControlProps<T extends string> {
  segments: Option<T>[];
  value: T;
  onValueChange: (v: T) => void;
  /** Fill the width (default) or hug the labels. */
  expand?: boolean;
  label?: string;
  disabled?: boolean;
  className?: string;
}

/**
 * ContrastSegmentedControl: a white 48px pill track with a hairline; the
 * selected segment is a solid black pill that slides to the choice.
 */
export function SegmentedControl<T extends string>({ segments, value, onValueChange, expand = true, label, disabled, className }: SegmentedControlProps<T>) {
  const n = segments.length;
  const index = Math.max(0, segments.findIndex((s) => s.value === value));
  const refs = React.useRef<(HTMLButtonElement | null)[]>([]);
  const move = (dir: 1 | -1, e: React.KeyboardEvent) => {
    e.preventDefault();
    let i = index;
    for (let k = 0; k < n; k++) {
      i = (i + dir + n) % n;
      if (!segments[i].disabled) break;
    }
    onValueChange(segments[i].value);
    refs.current[i]?.focus();
  };
  return (
    <div
      role="radiogroup"
      aria-label={label}
      aria-disabled={disabled || undefined}
      className={cn(
        "relative grid h-[48px] rounded-control border border-border-subtle bg-surface p-[4px]",
        expand ? "w-full" : "w-fit",
        className,
      )}
      style={{ gridTemplateColumns: `repeat(${n}, minmax(0, 1fr))` }}
    >
      <span
        aria-hidden
        className={cn(
          "absolute top-[4px] bottom-[4px] rounded-control transition-[inset-inline-start] duration-normal ease-standard",
          disabled ? "bg-action-disabled" : "bg-selected",
        )}
        style={{ width: `calc((100% - 8px) / ${n})`, insetInlineStart: `calc(4px + (100% - 8px) / ${n} * ${index})` }}
      />
      {segments.map((s, i) => {
        const on = i === index;
        return (
          <button
            key={s.value}
            ref={(el) => {
              refs.current[i] = el;
            }}
            type="button"
            role="radio"
            aria-checked={on}
            tabIndex={on ? 0 : -1}
            disabled={disabled || s.disabled}
            onClick={() => onValueChange(s.value)}
            onKeyDown={(e) => {
              const rtl = getComputedStyle(e.currentTarget).direction === "rtl";
              if (e.key === "ArrowRight") move(rtl ? -1 : 1, e);
              else if (e.key === "ArrowLeft") move(rtl ? 1 : -1, e);
              else if (e.key === "ArrowDown") move(1, e);
              else if (e.key === "ArrowUp") move(-1, e);
            }}
            className={cn(
              "state-layer relative z-10 flex min-w-0 items-center justify-center gap-xs rounded-control px-lg text-label-large transition-colors duration-normal",
              "-my-[4px] h-[48px]",
              on ? "font-bold text-on-selected" : "font-medium text-text-primary",
              (disabled || s.disabled) && !on && "cursor-not-allowed text-text-disabled",
              on && disabled && "text-on-action-disabled",
            )}
          >
            {s.icon && <Icon name={s.icon} size={20} />}
            <span className="truncate">{s.label}</span>
          </button>
        );
      })}
    </div>
  );
}

/* ── Quantity stepper ─────────────────────────────────────────────────── */

export interface QuantityStepperProps {
  value: number;
  onValueChange: (v: number) => void;
  /** What is counted ("Quantity", "Guests"). */
  semanticLabel: string;
  min?: number;
  max?: number;
  step?: number;
  disabled?: boolean;
  className?: string;
}

/** ContrastQuantityStepper: one 48px pill — minus, the value, plus. */
export function QuantityStepper({ value, onValueChange, semanticLabel, min = 0, max = 99, step = 1, disabled, className }: QuantityStepperProps) {
  const btn =
    "state-layer inline-flex size-[48px] items-center justify-center rounded-full text-text-primary disabled:cursor-not-allowed disabled:text-text-disabled";
  return (
    <div
      role="group"
      aria-label={semanticLabel}
      className={cn(
        "inline-flex h-[48px] items-center rounded-control border",
        disabled ? "border-border-disabled" : "border-border-strong",
        className,
      )}
      onKeyDown={(e) => {
        if (e.key === "ArrowUp" && value < max) onValueChange(Math.min(max, value + step));
        if (e.key === "ArrowDown" && value > min) onValueChange(Math.max(min, value - step));
      }}
    >
      <button type="button" className={btn} aria-label={`Decrease ${semanticLabel.toLowerCase()}`} disabled={disabled || value <= min} onClick={() => onValueChange(Math.max(min, value - step))}>
        <Icon name="remove" />
      </button>
      <output aria-live="polite" className={cn("tabular min-w-[40px] text-center text-title-medium", disabled && "text-text-disabled")}>
        {value}
      </output>
      <button type="button" className={btn} aria-label={`Increase ${semanticLabel.toLowerCase()}`} disabled={disabled || value >= max} onClick={() => onValueChange(Math.min(max, value + step))}>
        <Icon name="add" />
      </button>
    </div>
  );
}

/* ── Slider ───────────────────────────────────────────────────────────── */

export interface SliderProps {
  label: string;
  value: number;
  onValueChange: (v: number) => void;
  min?: number;
  max?: number;
  /** Discrete steps; omit for continuous. */
  divisions?: number;
  /** Formats the value readout. */
  format?: (v: number) => string;
  disabled?: boolean;
  className?: string;
}

/** ContrastSlider: label and value over a fully rounded 4px track with a round thumb. */
export function Slider({ label, value, onValueChange, min = 0, max = 1, divisions, format = (v) => `${Math.round(v * 100)}%`, disabled, className }: SliderProps) {
  const id = React.useId();
  const [dragging, setDragging] = React.useState(false);
  const step = divisions ? (max - min) / divisions : (max - min) / 100;
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      <div className="flex items-baseline justify-between gap-md">
        <span id={id} className={cn("text-title-small", disabled && "text-text-disabled")}>
          {label}
        </span>
        <span className={cn("tabular text-body-medium", disabled ? "text-text-disabled" : "text-text-secondary")}>{format(value)}</span>
      </div>
      <SL.Root
        aria-labelledby={id}
        value={[value]}
        min={min}
        max={max}
        step={step}
        disabled={disabled}
        onValueChange={(v) => onValueChange(v[0])}
        onPointerDown={() => setDragging(true)}
        onPointerUp={() => setDragging(false)}
        onLostPointerCapture={() => setDragging(false)}
        className="relative flex h-[48px] w-full touch-none select-none items-center"
      >
        <SL.Track className="relative h-[4px] grow overflow-hidden rounded-full bg-border-subtle">
          <SL.Range className={cn("absolute h-full rounded-full", disabled ? "bg-text-disabled" : "bg-selected")} />
        </SL.Track>
        <SL.Thumb
          aria-valuetext={format(value)}
          className={cn(
            "relative block size-[20px] rounded-full shadow-none transition-transform duration-fast",
            disabled ? "bg-text-disabled" : "bg-selected hover:scale-110",
          )}
        >
          {dragging && (
            <span className="absolute bottom-[calc(100%+8px)] left-1/2 -translate-x-1/2 whitespace-nowrap rounded-control bg-surface-inverse px-sm py-xxs text-label-small text-on-surface-inverse">
              {format(value)}
            </span>
          )}
        </SL.Thumb>
      </SL.Root>
    </div>
  );
}
