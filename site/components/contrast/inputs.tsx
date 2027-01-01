"use client";

import * as React from "react";
import { Popover as P } from "radix-ui";
import { Calendar } from "@/components/ui/calendar";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { Button, IconButton } from "./buttons";
import { slotted, useScopeAttrs, useWords } from "./scope";

/** ContrastFieldError: the alert icon and bold error line under a field. */
export function FieldError({ message, id, className }: { message: string; id?: string; className?: string }) {
  const say = useWords();
  return (
    <p id={id} className={cn("flex items-start gap-xs text-body-small font-bold text-status", className)}>
      <Icon name="error" size={16} className="mt-[2px]" />
      <span>
        <span className="sr-only">{say("Error")}: </span>
        {message}
      </span>
    </p>
  );
}

/**
 * The field box: 12px corners, a 2px ring when focused. White on the
 * canvas, the neutral fill on a card, sheet or dialog (`on-surface`), with a
 * 3:1 edge on both.
 */
const fieldBox = cn(
  "relative flex w-full items-center gap-md rounded-field border border-border-control has-[:disabled]:border-border-disabled bg-[var(--field-fill,var(--surface))] px-lg",
  "outline-none ring-inset transition-shadow duration-fast",
  "has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-border-selected",
  "has-[textarea:focus]:ring-2 has-[textarea:focus]:ring-border-selected has-[input:focus]:ring-2 has-[input:focus]:ring-border-selected",
);

/** The label inside the field: a placeholder at rest, on the top edge once focused or filled. */
const floatingLabel = (up: boolean, lead: boolean, tall: boolean) =>
  cn(
    "pointer-events-none absolute z-10 max-w-[calc(100%-32px)] origin-[0_50%] truncate transition-[top,inset-inline-start,font-size,color] duration-fast ease-standard",
    // The lower half takes the field's fill, so the edge stops under the words.
    "bg-[linear-gradient(transparent_calc(50%-1px),var(--field-fill,var(--surface))_calc(50%-1px))]",
    up
      ? "start-md top-0 -translate-y-1/2 px-xs text-body-small text-text-primary"
      : cn(lead ? "start-[52px]" : "start-lg", tall ? "top-lg" : "top-1/2 -translate-y-1/2", "bg-none text-body-large text-text-secondary"),
  );

export interface TextFieldProps
  extends Omit<React.InputHTMLAttributes<HTMLInputElement & HTMLTextAreaElement>, "prefix"> {
  /** Inside the field; floats onto its edge on focus or once there is a value. */
  label: string;
  /** Example input shown while empty and focused. */
  hint?: string;
  /** A line of help below the field. */
  helper?: string;
  /** An error: icon + bold message, 1px status stroke (2px when focused). */
  error?: string;
  /** A leading icon (mail, lock, search …). */
  prefixIcon?: ContrastIconName;
  /** Trailing content (a unit, an icon button). */
  suffix?: React.ReactNode;
  /** Marks the label "(optional)". */
  optional?: boolean;
  /** Masked input with a show/hide toggle. */
  obscure?: boolean;
  /** More than one line grows a multi-line field. */
  maxLines?: number;
  /** Shows a counter under the field. */
  maxLength?: number;
}

/** ContrastTextField: a 56px field with 12px corners and a label that floats. */
export const TextField = React.forwardRef<HTMLInputElement, TextFieldProps>(function TextField(
  { label, hint, helper, error, prefixIcon, suffix, optional, obscure, maxLines = 1, maxLength, disabled, readOnly, id, className, value, defaultValue, onChange, onFocus, onBlur, ...rest },
  ref,
) {
  const say = useWords();
  const auto = React.useId();
  const fid = id ?? auto;
  const [shown, setShown] = React.useState(false);
  const [len, setLen] = React.useState(String(value ?? defaultValue ?? "").length);
  const [focused, setFocused] = React.useState(false);
  const up = focused || (value !== undefined ? String(value).length > 0 : len > 0);
  const describedBy = [helper && !error ? `${fid}-helper` : null, error ? `${fid}-error` : null].filter(Boolean).join(" ") || undefined;
  const common = {
    id: fid,
    placeholder: up ? hint : undefined,
    disabled,
    readOnly,
    maxLength,
    value,
    defaultValue,
    "aria-invalid": error ? true : undefined,
    "aria-describedby": describedBy,
    onChange: (e: React.ChangeEvent<HTMLInputElement & HTMLTextAreaElement>) => {
      setLen(e.target.value.length);
      onChange?.(e);
    },
    onFocus: (e: React.FocusEvent<HTMLInputElement & HTMLTextAreaElement>) => {
      setFocused(true);
      onFocus?.(e);
    },
    onBlur: (e: React.FocusEvent<HTMLInputElement & HTMLTextAreaElement>) => {
      setFocused(false);
      // Autofill does not always fire change: read the value once more.
      setLen(e.target.value.length);
      onBlur?.(e);
    },
    className:
      "min-w-0 flex-1 bg-transparent text-body-large outline-none placeholder:text-text-secondary disabled:text-text-disabled disabled:cursor-not-allowed",
  };
  return (
    <div className={cn("flex flex-col gap-xs", className)}>
      <div
        className={cn(
          fieldBox,
          maxLines > 1 ? "items-start py-lg" : "min-h-[56px]",
          error && "border-status",
        )}
      >
        <label htmlFor={fid} className={cn(floatingLabel(up, !!prefixIcon, maxLines > 1), disabled && "text-text-disabled")}>
          {label}
          {optional && ` (${say("optional")})`}
        </label>
        {prefixIcon && <Icon name={prefixIcon} size={24} className={disabled ? "text-text-disabled" : "text-text-secondary"} />}
        {maxLines > 1 ? (
          <textarea rows={Math.min(maxLines, 3)} {...common} {...rest} className={cn(common.className, "resize-none leading-body")} />
        ) : (
          <input ref={ref} type={obscure && !shown ? "password" : rest.type ?? "text"} {...common} {...rest} />
        )}
        {obscure && (
          <button
            type="button"
            onClick={() => setShown((s) => !s)}
            aria-label={say(shown ? "Hide password" : "Show password")}
            aria-pressed={shown}
            className="state-layer -me-md inline-flex size-[48px] shrink-0 items-center justify-center rounded-full text-text-secondary"
          >
            <Icon name={shown ? "hidden" : "visible"} />
          </button>
        )}
        {suffix}
      </div>
      {(error || helper || maxLength) && (
        <div className="flex items-start gap-md px-lg">
          <div className="flex-1">
            {error ? (
              <FieldError id={`${fid}-error`} message={error} />
            ) : helper ? (
              <p id={`${fid}-helper`} className="text-body-small text-text-secondary">
                {helper}
              </p>
            ) : null}
          </div>
          {maxLength && (
            <span className="tabular text-body-small text-text-secondary" aria-live="polite">
              {len}/{maxLength}
            </span>
          )}
        </div>
      )}
    </div>
  );
});

export interface SearchFieldProps extends Omit<React.InputHTMLAttributes<HTMLInputElement>, "onChange" | "onSubmit"> {
  hint?: string;
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  onSubmit?: (value: string) => void;
  /** What screen readers announce (defaults to the hint). */
  semanticLabel?: string;
}

/** ContrastSearchField: a white pill with a 1px edge — magnifier, hint, clear once there is text. */
export function SearchField({ hint = "Search", value, defaultValue, onChange, onSubmit, disabled, semanticLabel, className, ...rest }: SearchFieldProps) {
  const say = useWords();
  const [inner, setInner] = React.useState(defaultValue ?? "");
  const v = value ?? inner;
  const ref = React.useRef<HTMLInputElement>(null);
  const set = (s: string) => {
    if (value === undefined) setInner(s);
    onChange?.(s);
  };
  return (
    <form
      role="search"
      onSubmit={(e) => {
        e.preventDefault();
        onSubmit?.(v);
      }}
      className={cn(
        fieldBox,
        "min-h-[56px] rounded-control border-border-control bg-surface pe-xs",
        disabled && "text-text-disabled",
        className,
      )}
    >
      <Icon name="search" className={disabled ? "text-text-disabled" : "text-text-primary"} />
      <input
        ref={ref}
        type="search"
        value={v}
        disabled={disabled}
        aria-label={semanticLabel ?? say(hint)}
        placeholder={say(hint)}
        onChange={(e) => set(e.target.value)}
        className="min-w-0 flex-1 bg-transparent text-body-large outline-none placeholder:text-text-secondary disabled:cursor-not-allowed [&::-webkit-search-cancel-button]:hidden"
        {...rest}
      />
      {v && !disabled && (
        <button
          type="button"
          aria-label={say("Clear search")}
          onClick={() => {
            set("");
            ref.current?.focus();
          }}
          className="state-layer inline-flex size-[48px] shrink-0 items-center justify-center rounded-full text-text-secondary"
        >
          <Icon name="close" />
        </button>
      )}
    </form>
  );
}

export interface DateFieldProps {
  label: string;
  value?: Date;
  onChange?: (d: Date | undefined) => void;
  first?: Date;
  last?: Date;
  hint?: string;
  helper?: string;
  error?: string;
  optional?: boolean;
  disabled?: boolean;
  className?: string;
  /** Start with the calendar open (documentation previews). */
  defaultOpen?: boolean;
}

const fmt = (d: Date) => d.toLocaleDateString(undefined, { day: "numeric", month: "short", year: "numeric" });

/** ContrastDateField: a read-only field that opens the themed calendar (ContrastDatePicker). */
export function DateField({ label, value, onChange, first, last, hint = "Select a date", helper, error, optional, disabled, className, defaultOpen }: DateFieldProps) {
  const say = useWords();
  const id = React.useId();
  const [open, setOpen] = React.useState(!!defaultOpen);
  const scope = useScopeAttrs();
  return (
    <div className={cn("flex flex-col gap-xs", className)}>
      <P.Root open={open} onOpenChange={setOpen}>
        <P.Trigger {...slotted} disabled={disabled}>
          <button
            type="button"
            aria-labelledby={`${id}-label ${id}-value`}
            aria-describedby={error ? `${id}-error` : helper ? `${id}-helper` : undefined}
            className={cn(
              fieldBox,
              "min-h-[56px] text-start focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-border-selected",
              error && "border-status",
              disabled && "cursor-not-allowed border-border-disabled text-text-disabled",
            )}
          >
            <span id={`${id}-label`} className={cn(floatingLabel(!!value || open, true, false), disabled && "text-text-disabled")}>
              {label}
              {optional && ` (${say("optional")})`}
            </span>
            <Icon name="calendar" className={disabled ? "text-text-disabled" : "text-text-secondary"} />
            <span id={`${id}-value`} className={cn("flex-1 text-body-large", !value && "text-text-secondary", disabled && "text-text-disabled")}>
              {value ? fmt(value) : open ? say(hint) : <span className="sr-only">{say(hint)}</span>}
            </span>
          </button>
        </P.Trigger>
        <P.Portal>
          <P.Content
            align="start"
            sideOffset={8}
            dir={scope.dir}
            className={cn(
              scope.className,
              "z-50 rounded-dialog border border-[var(--border-floating)] bg-surface p-md text-text-primary shadow-floating",
              "data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=open]:zoom-in-95",
            )}
          >
            <p className="px-sm pb-xs text-label-medium text-text-secondary">{label}</p>
            <Calendar
              mode="single"
              selected={value}
              defaultMonth={value}
              onSelect={(d) => {
                onChange?.(d);
                setOpen(false);
              }}
              disabled={[...(first ? [{ before: first }] : []), ...(last ? [{ after: last }] : [])]}
              className="bg-transparent p-0 [--cell-radius:9999px] [--cell-size:44px]"
            />
          </P.Content>
        </P.Portal>
      </P.Root>
      {(error || helper) && (
        <div className="px-lg">
          {error ? <FieldError id={`${id}-error`} message={error} /> : <p id={`${id}-helper`} className="text-body-small text-text-secondary">{helper}</p>}
        </div>
      )}
    </div>
  );
}

/* ── Promo code ───────────────────────────────────────────────────────── */

export interface PromoCodeFieldProps {
  onApply: (code: string) => void;
  /** The code in force; shows it in place of the field. */
  applied?: string;
  /** What the code gives ("20% off"). */
  appliedSummary?: string;
  onRemove?: () => void;
  /** Why the last code was refused. */
  error?: string;
  onChange?: (v: string) => void;
  label?: string;
  applyLabel?: string;
  removeLabel?: string;
  className?: string;
}

/** ContrastPromoCodeField: one discount code — typed, refused or applied. */
export function PromoCodeField({ onApply, applied, appliedSummary, onRemove, error, onChange, label = "Promo code", applyLabel = "Apply", removeLabel = "Remove code", className }: PromoCodeFieldProps) {
  const say = useWords();
  const [code, setCode] = React.useState("");
  if (applied) {
    return (
      <div role="status" className={cn("flex min-h-[56px] items-center gap-md rounded-field border-[1.5px] border-border-selected bg-surface-selected ps-lg pe-xs text-on-surface-selected", className)}>
        <Icon name="discount" />
        <span className="flex min-w-0 flex-1 flex-col py-sm">
          <bdi dir="ltr" className="text-title-small font-bold rtl:text-end">
            {applied}
          </bdi>
          {appliedSummary && <span className="text-body-small">{appliedSummary}</span>}
        </span>
        {onRemove && <IconButton icon="close" semanticLabel={say(removeLabel)} onClick={onRemove} noTooltip />}
      </div>
    );
  }
  return (
    <form
      className={cn("flex items-start gap-sm", className)}
      onSubmit={(e) => {
        e.preventDefault();
        const c = code.trim();
        if (!c) return;
        onApply(c);
        setCode("");
      }}
    >
      <TextField
        label={say(label)}
        prefixIcon="discount"
        dir="ltr"
        autoCapitalize="characters"
        autoComplete="off"
        spellCheck={false}
        value={code}
        error={error}
        onChange={(e) => {
          setCode(e.target.value);
          onChange?.(e.target.value);
        }}
        className="min-w-0 flex-1"
      />
      <Button type="submit" label={say(applyLabel)} variant="secondary" size="large" disabled={!code.trim()} />
    </form>
  );
}
