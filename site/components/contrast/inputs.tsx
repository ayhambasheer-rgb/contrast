"use client";

import * as React from "react";
import { Popover as P } from "radix-ui";
import { Calendar } from "@/components/ui/calendar";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { useScopeAttrs } from "./scope";

/** ContrastFieldError: the alert icon and bold error line under a field. */
export function FieldError({ message, id, className }: { message: string; id?: string; className?: string }) {
  return (
    <p id={id} className={cn("flex items-start gap-xs text-body-small font-bold text-status", className)}>
      <Icon name="error" size={16} className="mt-[2px]" />
      <span>
        <span className="sr-only">Error: </span>
        {message}
      </span>
    </p>
  );
}

function FieldLabel({
  htmlFor,
  label,
  optional,
  disabled,
  id,
}: {
  htmlFor?: string;
  label: string;
  optional?: boolean;
  disabled?: boolean;
  id?: string;
}) {
  return (
    <label
      id={id}
      htmlFor={htmlFor}
      className={cn("text-title-small", disabled ? "text-text-disabled" : "text-text-primary")}
    >
      {label}
      {optional && <span className="text-body-medium text-text-secondary"> (optional)</span>}
    </label>
  );
}

/** The filled field box: grey fill, 12px corners, 2px ring when focused. */
const fieldBox = cn(
  "flex w-full items-center gap-md rounded-field bg-[var(--field-fill,var(--surface-muted))] px-lg",
  "outline-none ring-inset transition-shadow duration-fast",
  "has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-border-selected",
  "has-[textarea:focus]:ring-2 has-[textarea:focus]:ring-border-selected has-[input:focus]:ring-2 has-[input:focus]:ring-border-selected",
);

export interface TextFieldProps
  extends Omit<React.InputHTMLAttributes<HTMLInputElement & HTMLTextAreaElement>, "prefix"> {
  /** Always-visible label above the field (never a placeholder substitute). */
  label: string;
  /** Example input shown while empty. */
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

/** ContrastTextField: a labelled 56px filled field with 12px corners. */
export const TextField = React.forwardRef<HTMLInputElement, TextFieldProps>(function TextField(
  { label, hint, helper, error, prefixIcon, suffix, optional, obscure, maxLines = 1, maxLength, disabled, readOnly, id, className, value, defaultValue, onChange, ...rest },
  ref,
) {
  const auto = React.useId();
  const fid = id ?? auto;
  const [shown, setShown] = React.useState(false);
  const [len, setLen] = React.useState(String(value ?? defaultValue ?? "").length);
  const describedBy = [helper && !error ? `${fid}-helper` : null, error ? `${fid}-error` : null].filter(Boolean).join(" ") || undefined;
  const common = {
    id: fid,
    placeholder: hint,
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
    className:
      "min-w-0 flex-1 bg-transparent text-body-large outline-none placeholder:text-text-secondary disabled:text-text-disabled disabled:cursor-not-allowed",
  };
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      <FieldLabel htmlFor={fid} label={label} optional={optional} disabled={disabled} />
      <div
        className={cn(
          fieldBox,
          maxLines > 1 ? "items-start py-lg" : "min-h-[56px]",
          error && "ring-1 ring-status has-[:focus-visible]:ring-2 has-[input:focus]:ring-2",
          disabled && "opacity-100",
        )}
      >
        {prefixIcon && <Icon name={prefixIcon} size={24} className={disabled ? "text-text-disabled" : "text-text-secondary"} />}
        {maxLines > 1 ? (
          <textarea rows={Math.min(maxLines, 4)} {...common} {...rest} className={cn(common.className, "resize-none leading-body")} />
        ) : (
          <input ref={ref} type={obscure && !shown ? "password" : rest.type ?? "text"} {...common} {...rest} />
        )}
        {obscure && (
          <button
            type="button"
            onClick={() => setShown((s) => !s)}
            aria-label={shown ? "Hide password" : "Show password"}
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

/** ContrastSearchField: the filled pill — magnifier, hint, clear once there is text. */
export function SearchField({ hint = "Search", value, defaultValue, onChange, onSubmit, disabled, semanticLabel, className, ...rest }: SearchFieldProps) {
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
        "min-h-[56px] rounded-control pe-xs",
        disabled && "text-text-disabled",
        className,
      )}
    >
      <Icon name="search" className={disabled ? "text-text-disabled" : "text-text-secondary"} />
      <input
        ref={ref}
        type="search"
        value={v}
        disabled={disabled}
        aria-label={semanticLabel ?? hint}
        placeholder={hint}
        onChange={(e) => set(e.target.value)}
        className="min-w-0 flex-1 bg-transparent text-body-large outline-none placeholder:text-text-secondary disabled:cursor-not-allowed [&::-webkit-search-cancel-button]:hidden"
        {...rest}
      />
      {v && !disabled && (
        <button
          type="button"
          aria-label="Clear search"
          onClick={() => {
            set("");
            ref.current?.focus();
          }}
          className="state-layer inline-flex size-[48px] shrink-0 items-center justify-center rounded-full text-text-secondary"
        >
          <Icon name="clear" />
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
  const id = React.useId();
  const [open, setOpen] = React.useState(!!defaultOpen);
  const scope = useScopeAttrs();
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      <FieldLabel id={`${id}-label`} label={label} optional={optional} disabled={disabled} />
      <P.Root open={open} onOpenChange={setOpen}>
        <P.Trigger asChild disabled={disabled}>
          <button
            type="button"
            aria-labelledby={`${id}-label ${id}-value`}
            aria-describedby={error ? `${id}-error` : helper ? `${id}-helper` : undefined}
            className={cn(
              fieldBox,
              "min-h-[56px] justify-between text-start focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-border-selected",
              error && "ring-1 ring-status",
              disabled && "cursor-not-allowed text-text-disabled",
            )}
          >
            <span id={`${id}-value`} className={cn("text-body-large", !value && "text-text-secondary", disabled && "text-text-disabled")}>
              {value ? fmt(value) : hint}
            </span>
            <Icon name="calendar" className={disabled ? "text-text-disabled" : "text-text-secondary"} />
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
            <p className="px-sm pb-xs text-label-small uppercase text-text-secondary">{label}</p>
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
