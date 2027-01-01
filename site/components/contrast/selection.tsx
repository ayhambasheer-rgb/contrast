"use client";

import * as React from "react";
import { Checkbox as CB, RadioGroup as RG, Switch as SW, Slider as SL } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { IconButton } from "./buttons";
import { FieldError } from "./inputs";
import { useWords } from "./scope";

// One selection grammar for every control below: what you chose is a 1.5px ink
// outline, never a solid fill (chips, segments and checkboxes add the pale
// fill; cards and rows stay white). Solid ink is for what is measured or set.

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
            "mt-[2px] inline-flex size-[20px] shrink-0 items-center justify-center rounded-xs border-2 border-border-strong bg-transparent",
            "transition-colors duration-fast data-[state=checked]:border-border-selected data-[state=checked]:bg-surface-selected data-[state=checked]:text-on-surface-selected",
            "data-[state=indeterminate]:border-border-selected data-[state=indeterminate]:bg-surface-selected data-[state=indeterminate]:text-on-surface-selected",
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
  icon?: ContrastIconName;
  disabled?: boolean;
  className?: string;
}

/** ContrastSwitch: a 52×32 pill track; on carries a check in the thumb. */
export function Switch({ label, checked, defaultChecked, onCheckedChange, description, icon, disabled, className }: SwitchProps) {
  const id = React.useId();
  return (
    <label
      htmlFor={id}
      className={cn("flex min-h-[48px] items-center gap-lg py-sm", disabled ? "cursor-not-allowed" : "cursor-pointer", className)}
    >
      {icon && <Icon name={icon} className={disabled ? "text-text-disabled" : "text-text-secondary"} />}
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
  /** Lifts the chip, for chips over a map or photo. */
  elevated?: boolean;
  disabled?: boolean;
  className?: string;
}

/** ContrastChip: a 32px pill (48px target) for filters, choices and entered values. Choosing one never changes its width. */
export function Chip({ label, kind = "filter", selected = false, onSelectedChange, onDelete, icon, elevated, disabled, className }: ChipProps) {
  const say = useWords();
  const base = cn(
    "inline-flex h-[32px] items-center rounded-control text-label-large transition-colors duration-fast ease-standard",
    disabled
      ? "cursor-not-allowed border border-border-disabled bg-action-disabled text-on-action-disabled"
      : selected
        ? "border-[1.5px] border-border-selected bg-surface-selected text-on-surface-selected"
        : elevated
          ? "border border-transparent bg-surface text-text-primary shadow-floating"
          : "border border-border-control bg-surface text-text-primary",
    className,
  );
  if (kind === "input") {
    return (
      <span className={cn(base, "gap-sm ps-md pe-none")}>
        {icon && <Icon name={icon} size={18} className="text-text-secondary" />}
        <span>{label}</span>
        <button
          type="button"
          disabled={disabled}
          onClick={onDelete}
          aria-label={say("Remove {label}", { label })}
          className="state-layer hit-target inline-flex size-[30px] items-center justify-center rounded-full disabled:cursor-not-allowed"
        >
          <Icon name="close" size={16} />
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
      onClick={() => {
        if (kind === "choice" && selected) return;
        onSelectedChange?.(!selected);
      }}
      // The chosen edge is half a pixel thicker on each side; the resting chip
      // makes up for it, so a row of chips never shifts.
      className={cn(base, "state-layer hit-target", selected && !disabled ? "px-[15px]" : "px-[15.5px]")}
    >
      {icon ? (
        <>
          <Icon name={selected ? "check" : icon} size={18} className={cn("me-sm", !selected && !disabled && "text-text-secondary")} />
          <span>{label}</span>
        </>
      ) : selected ? (
        <>
          <Icon name="check" size={18} className="me-xs" />
          <span>{label}</span>
        </>
      ) : (
        <span className="px-[11px]">{label}</span>
      )}
    </button>
  );
}

/** ContrastSuggestionChip: a search or prompt to run with one tap; never selected. */
export function SuggestionChip({ label, onClick, icon, kind, className }: { label: string; onClick?: () => void; icon?: ContrastIconName; kind?: "recent" | "popular"; className?: string }) {
  const lead = icon ?? (kind === "recent" ? "time" : kind === "popular" ? "search" : undefined);
  return (
    <button type="button" onClick={onClick} className={cn("state-layer hit-target inline-flex h-[32px] items-center gap-sm rounded-control border border-border-control bg-surface px-lg text-label-large text-text-primary", className)}>
      {lead && <Icon name={lead} size={18} className="text-text-secondary" />}
      {label}
    </button>
  );
}

/** ContrastChipGroup: chips in wrapping rows, 8px apart across and down. */
export function ChipGroup({ children, label, className }: { children: React.ReactNode; label?: string; className?: string }) {
  return (
    <div role={label ? "group" : undefined} aria-label={label} className={cn("flex flex-wrap gap-sm", className)}>
      {children}
    </div>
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
 * ContrastSegmentedControl: a white 40px pill track with a hairline in a 48px
 * row; the selected segment is a 32px pill, outlined like a chosen chip, that
 * slides to the choice.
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
        "relative my-[4px] grid h-[40px] rounded-control border border-border-control bg-surface px-[3px]",
        disabled && "border-border-disabled",
        expand ? "w-full" : "w-fit",
        className,
      )}
      style={{ gridTemplateColumns: `repeat(${n}, minmax(0, 1fr))` }}
    >
      <span
        aria-hidden
        className={cn(
          "absolute top-[3px] bottom-[3px] rounded-control border-[1.5px] transition-[inset-inline-start] duration-spring ease-spring",
          disabled ? "border-border-disabled bg-action-disabled" : "border-border-selected bg-surface-selected",
        )}
        style={{ width: `calc((100% - 6px) / ${n})`, insetInlineStart: `calc(3px + (100% - 6px) / ${n} * ${index})` }}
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
              "relative z-10 flex min-w-0 items-center justify-center gap-xs rounded-control px-md text-label-large transition-colors duration-fast",
              "-my-[5px] h-[48px] focus-visible:outline-offset-[-6px]",
              on ? "text-on-surface-selected" : "text-text-primary",
              (disabled || s.disabled) && !on && "cursor-not-allowed text-text-disabled",
              on && disabled && "text-on-action-disabled",
            )}
          >
            {s.icon && <Icon name={s.icon} size={18} />}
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
  /** Smaller discs for tight rows. */
  compact?: boolean;
  disabled?: boolean;
  className?: string;
}

/**
 * ContrastQuantityStepper: two outlined discs around the value, minus always on
 * the left like a number line. With `min` 0 the last minus is a bin.
 */
export function QuantityStepper({ value, onValueChange, semanticLabel, min = 0, max = 99, step = 1, compact, disabled, className }: QuantityStepperProps) {
  const say = useWords();
  const removes = min === 0 && value === step;
  return (
    <div
      role="group"
      dir="ltr"
      aria-label={semanticLabel}
      className={cn("inline-flex items-center", className)}
      onKeyDown={(e) => {
        if (e.key === "ArrowUp" && value < max) onValueChange(Math.min(max, value + step));
        if (e.key === "ArrowDown" && value > min) onValueChange(Math.max(min, value - step));
      }}
    >
      <IconButton
        icon={removes ? "delete" : "remove"}
        semanticLabel={say(removes ? "Remove {label}" : "Decrease {label}", { label: semanticLabel })}
        variant="outlined"
        compact={compact}
        noTooltip
        disabled={disabled || value <= min}
        onClick={() => onValueChange(Math.max(min, value - step))}
      />
      <output aria-live="polite" className={cn("tabular min-w-[32px] text-center text-title-medium", disabled ? "text-text-disabled" : "text-text-primary")}>
        {value}
      </output>
      <IconButton
        icon="add"
        semanticLabel={say("Increase {label}", { label: semanticLabel })}
        variant="outlined"
        compact={compact}
        noTooltip
        disabled={disabled || value >= max}
        onClick={() => onValueChange(Math.min(max, value + step))}
      />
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
            disabled ? "bg-text-disabled" : "bg-selected",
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

/* ── Range slider ─────────────────────────────────────────────────────── */

export interface RangeSliderProps {
  label: string;
  value: [number, number];
  onValueChange: (v: [number, number]) => void;
  min: number;
  max: number;
  divisions?: number;
  format?: (v: number) => string;
  /** Writes the whole range; "20 to 80" by default. */
  rangeLabel?: (from: string, to: string) => string;
  disabled?: boolean;
  className?: string;
}

/** ContrastRangeSlider: a from–to range with its bounds written in words, so it reads the same in RTL. */
export function RangeSlider({ label, value, onValueChange, min, max, divisions, format = (v) => String(Math.round(v)), rangeLabel = (a, b) => `${a} to ${b}`, disabled, className }: RangeSliderProps) {
  const say = useWords();
  const ink = disabled ? "bg-text-disabled" : "bg-selected";
  return (
    <div className={cn("flex flex-col", className)}>
      <div className="flex flex-wrap items-baseline justify-between gap-x-md text-label-large">
        <span>{label}</span>
        <span className="tabular text-text-secondary">{rangeLabel(format(value[0]), format(value[1]))}</span>
      </div>
      <SL.Root
        value={value}
        min={min}
        max={max}
        step={(max - min) / (divisions ?? 100)}
        disabled={disabled}
        onValueChange={(v) => onValueChange([v[0], v[1]])}
        className="relative flex h-[48px] w-full touch-none select-none items-center"
      >
        <SL.Track className="relative h-[4px] grow overflow-hidden rounded-full bg-border-subtle">
          <SL.Range className={cn("absolute h-full rounded-full", ink)} />
        </SL.Track>
        {(["from", "to"] as const).map((k, i) => (
          <SL.Thumb key={k} aria-label={`${label}, ${say(k)}`} aria-valuetext={format(value[i])} className={cn("hit-target block size-[20px] rounded-full", ink)} />
        ))}
      </SL.Root>
    </div>
  );
}

/* ── Options ──────────────────────────────────────────────────────────── */

/** ContrastRadio: the radio mark, for option rows of your own. */
export function Radio({ selected, size = 20, className }: { selected: boolean; size?: number; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn("inline-flex shrink-0 items-center justify-center rounded-full border-2 bg-surface transition-colors duration-fast", selected ? "border-border-selected" : "border-border-strong", className)}
      style={{ width: size, height: size }}
    >
      <span className={cn("size-1/2 rounded-full bg-border-selected transition-transform duration-fast", selected ? "scale-100" : "scale-0")} />
    </span>
  );
}

/** A checkbox that only shows a state; the row around it is the control. */
function CheckMark({ checked }: { checked: boolean }) {
  return (
    <span
      aria-hidden
      className={cn(
        "inline-flex size-[20px] shrink-0 items-center justify-center rounded-xs border-2 transition-colors duration-fast",
        checked ? "border-border-selected bg-surface-selected text-on-surface-selected" : "border-border-strong",
      )}
    >
      {checked && <Icon name="check" size={16} strokeWidth={2.5} />}
    </span>
  );
}

/** White either way; the ink outline is drawn over the content, so nothing moves. */
const choiceShell = (selected: boolean, radius: string) =>
  cn(
    "on-surface relative w-full border border-border-control bg-surface text-start text-text-primary",
    "after:pointer-events-none after:absolute after:-inset-px after:rounded-[inherit] after:border-[1.5px] after:transition-colors after:duration-fast after:content-['']",
    selected ? "after:border-border-selected" : "after:border-transparent",
    radius,
  );

export interface OptionTileProps {
  title: string;
  selected: boolean;
  onSelect?: () => void;
  subtitle?: string;
  icon?: ContrastIconName;
  /** Before the radio: a price, a tag. */
  trailing?: React.ReactNode;
  disabled?: boolean;
  className?: string;
}

/** ContrastOptionTile: one simple option in a single choice, with a radio at its end. Group them in a `role="radiogroup"`. */
export function OptionTile({ title, selected, onSelect, subtitle, icon, trailing, disabled, className }: OptionTileProps) {
  return (
    <button
      type="button"
      role="radio"
      aria-checked={selected}
      disabled={disabled}
      onClick={onSelect}
      className={cn(choiceShell(selected, "rounded-container"), "flex min-h-[56px] items-center gap-md px-lg py-md disabled:cursor-not-allowed disabled:opacity-[var(--opacity-unavailable)]", className)}
    >
      {icon && <Icon name={icon} className={selected ? "" : "text-text-secondary"} />}
      <span className="flex min-w-0 flex-1 flex-col">
        <span className="text-label-large">{title}</span>
        {subtitle && <span className="text-body-small text-text-secondary">{subtitle}</span>}
      </span>
      {trailing}
      <Radio selected={selected} />
    </button>
  );
}

export interface SelectCardProps {
  title: string;
  selected: boolean;
  onSelect?: () => void;
  /** An avatar or thumbnail. */
  leading?: React.ReactNode;
  subtitle?: string;
  tag?: React.ReactNode;
  /** Opens the full details. */
  onInfo?: () => void;
  infoLabel?: string;
  className?: string;
}

/** ContrastSelectCard: one rich option in a single choice — a radio, a picture, a title. */
export function SelectCard({ title, selected, onSelect, leading, subtitle, tag, onInfo, infoLabel = "Details", className }: SelectCardProps) {
  const say = useWords();
  return (
    <div className={cn(choiceShell(selected, "rounded-card"), "flex items-center", className)}>
      <button type="button" role="radio" aria-checked={selected} onClick={onSelect} className="flex min-w-0 flex-1 items-center gap-md rounded-card p-lg text-start">
        <Radio selected={selected} size={28} />
        {leading}
        <span className="flex min-w-0 flex-1 flex-col items-start gap-xs">
          <span className="line-clamp-2 text-title-medium font-bold">{title}</span>
          {subtitle && <span className="text-body-small text-text-secondary">{subtitle}</span>}
          {tag}
        </span>
      </button>
      {onInfo && <IconButton icon="info" semanticLabel={say(infoLabel)} onClick={onInfo} className="me-md" />}
    </div>
  );
}

/** ContrastOptionChip: a product's size or variant, with its price; sold-out ones are struck through. */
export function OptionChip({ label, selected, onSelect, detail, available = true, soldOutLabel = "sold out", className }: { label: string; selected: boolean; onSelect?: () => void; detail?: string; available?: boolean; soldOutLabel?: string; className?: string }) {
  const say = useWords();
  const on = selected && available;
  return (
    <button
      type="button"
      role="radio"
      aria-checked={on}
      aria-label={[label, detail, available ? null : say(soldOutLabel)].filter(Boolean).join(", ")}
      disabled={!available}
      onClick={onSelect}
      className={cn(choiceShell(on, "rounded-container"), "flex min-h-[48px] w-auto min-w-[48px] flex-col items-center justify-center px-lg py-sm disabled:cursor-not-allowed", on && "bg-surface-selected", className)}
    >
      <span className={cn("text-label-large", !available && "text-text-disabled line-through")}>{label}</span>
      {detail && <span className="text-body-small text-text-secondary">{detail}</span>}
    </button>
  );
}

/** ContrastAddOnCard: one paid extra at checkout — a checkbox card, off by default. */
export function AddOnCard({ title, price, checked, onCheckedChange, unit, image, className }: { title: string; price: string; checked: boolean; onCheckedChange?: (v: boolean) => void; unit?: string; image?: React.ReactNode; className?: string }) {
  return (
    <button type="button" role="checkbox" aria-checked={checked} onClick={() => onCheckedChange?.(!checked)} className={cn(choiceShell(checked, "rounded-card"), "flex items-center gap-md px-lg py-md", className)}>
      <CheckMark checked={checked} />
      <span className="flex min-w-0 flex-1 flex-col gap-xxs">
        <span className="text-title-small font-bold">{title}</span>
        <span className="text-body-small">
          <span className="tabular font-semibold">{price}</span>
          {unit && <span className="text-text-secondary"> · {unit}</span>}
        </span>
      </span>
      {image && <span className="size-[56px] shrink-0 overflow-hidden rounded-container">{image}</span>}
    </button>
  );
}

/** ContrastChecklistItem: a to-do; tap anywhere to tick it off. */
export function ChecklistItem({ title, done, onDoneChange, subtitle, className }: { title: string; done: boolean; onDoneChange?: (v: boolean) => void; subtitle?: string; className?: string }) {
  return (
    <button type="button" role="checkbox" aria-checked={done} onClick={() => onDoneChange?.(!done)} className={cn("state-layer flex min-h-[64px] w-full items-center gap-md rounded-container bg-surface px-lg py-sm text-start text-text-primary", className)}>
      <span className="flex min-w-0 flex-1 flex-col">
        <span className={cn("text-body-large transition-colors duration-fast", done && "text-text-secondary")}>{title}</span>
        {subtitle && <span className="text-body-medium text-text-secondary">{subtitle}</span>}
      </span>
      <CheckMark checked={done} />
    </button>
  );
}
