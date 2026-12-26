"use client";

import * as React from "react";
import { Dialog as D } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, statusMeta, type ContrastIconName, type ContrastStatus } from "./icon";
import { Button, IconButton } from "./buttons";
import { useContrastScope, useScopeAttrs } from "./scope";

export { Spinner } from "./spinner";
export { Tooltip } from "./tooltip";

/* ── Notice ───────────────────────────────────────────────────────────── */

export interface NoticeProps {
  message: string;
  status?: ContrastStatus;
  title?: string;
  actionLabel?: string;
  onAction?: () => void;
  onDismiss?: () => void;
  className?: string;
}

/**
 * ContrastNotice: a persistent inline banner. Status without colour —
 * info/success a hairline, warning 2px, error 2px + a 4px leading bar and
 * a bold title.
 */
export function Notice({ message, status = "info", title, actionLabel, onAction, onDismiss, className }: NoticeProps) {
  const meta = statusMeta[status];
  const isError = status === "error";
  return (
    <div
      role={isError ? "alert" : "status"}
      className={cn(
        "flex overflow-hidden rounded-container bg-surface text-text-primary",
        meta.strong ? "border-2 border-border-selected" : "border border-border-strong",
        className,
      )}
    >
      {isError && <span aria-hidden className="w-[4px] shrink-0 bg-status" />}
      <div className="flex flex-1 items-start gap-md py-md ps-lg pe-xs">
        <Icon name={meta.icon} className="mt-xxs text-status" />
        <div className="flex min-w-0 flex-1 flex-col items-start gap-xxs pe-md">
          <span className="sr-only">{meta.label}: </span>
          {title && <p className={cn("text-title-small", isError && "font-bold")}>{title}</p>}
          <p className="text-body-medium">{message}</p>
          {actionLabel && <Button label={actionLabel} onClick={onAction} variant="secondary" size="small" className="mt-xs" />}
        </div>
        {onDismiss && <IconButton icon="close" semanticLabel="Dismiss" onClick={onDismiss} className="-my-xs" noTooltip />}
      </div>
    </div>
  );
}

/* ── Toast ────────────────────────────────────────────────────────────── */

export interface ToastOptions {
  message: string;
  status?: ContrastStatus;
  actionLabel?: string;
  onAction?: () => void;
  /** ms: 4000 by default, 10000 with an action. */
  duration?: number;
}
type ToastItem = ToastOptions & { id: number };
const ToastContext = React.createContext<{ show: (t: ToastOptions) => void } | null>(null);

/** ContrastToast.show: `const toast = useToast(); toast.show({ message })`. */
export function useToast() {
  const ctx = React.useContext(ToastContext);
  if (!ctx) throw new Error("useToast needs a <ToastProvider>");
  return ctx;
}

/** Hosts toasts for a region (the page, a preview or a phone frame). */
export function ToastProvider({ children, className }: { children: React.ReactNode; className?: string }) {
  const [items, setItems] = React.useState<ToastItem[]>([]);
  const show = React.useCallback((t: ToastOptions) => {
    const id = Date.now() + Math.random();
    setItems([{ ...t, id }]);
    const ms = t.duration ?? (t.actionLabel ? 10000 : 4000);
    setTimeout(() => setItems((xs) => xs.filter((x) => x.id !== id)), ms);
  }, []);
  const value = React.useMemo(() => ({ show }), [show]);
  return (
    <ToastContext.Provider value={value}>
      {children}
      <div aria-live="polite" className={cn("pointer-events-none absolute inset-x-lg bottom-lg z-40 flex flex-col items-center gap-sm", className)}>
        {items.map((t) => (
          <ToastView key={t.id} {...t} onClose={() => setItems((xs) => xs.filter((x) => x.id !== t.id))} />
        ))}
      </div>
    </ToastContext.Provider>
  );
}

/** The toast surface: inverse fill, status icon, one line, optional Undo. A pill at one line. */
export function ToastView({ message, status, actionLabel, onAction, onClose, className }: ToastOptions & { onClose?: () => void; className?: string }) {
  return (
    <div
      role="status"
      className={cn(
        "pointer-events-auto flex min-h-[56px] w-full max-w-[560px] items-center gap-md rounded-toast bg-surface-inverse py-sm ps-xl pe-sm text-on-surface-inverse shadow-floating",
        "animate-[contrast-toast-in_var(--motion-slow)_var(--ease-enter)]",
        !actionLabel && "pe-xl",
        className,
      )}
    >
      {status && <Icon name={statusMeta[status].icon} />}
      {status && <span className="sr-only">{statusMeta[status].label}: </span>}
      <span className="flex-1 text-body-medium">{message}</span>
      {actionLabel && (
        <button
          type="button"
          onClick={() => {
            onAction?.();
            onClose?.();
          }}
          className="state-layer min-h-[40px] shrink-0 rounded-control px-md text-label-large underline underline-offset-[3px]"
        >
          {actionLabel}
        </button>
      )}
    </div>
  );
}

/* ── Dialog ───────────────────────────────────────────────────────────── */

function Overlay({ className }: { className?: string }) {
  return (
    <D.Overlay
      className={cn(
        "fixed inset-0 z-50 bg-scrim data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=closed]:animate-out data-[state=closed]:fade-out-0",
        className,
      )}
    />
  );
}

export interface DialogProps {
  open?: boolean;
  defaultOpen?: boolean;
  onOpenChange?: (o: boolean) => void;
  /** The element that opens it. */
  trigger?: React.ReactNode;
  /** A question or statement. */
  title: string;
  /** The consequence. */
  message?: string;
  content?: React.ReactNode;
  icon?: ContrastIconName;
  /** End-aligned actions: a tertiary dismiss and one confirm repeating the verb. */
  actions?: React.ReactNode;
}

/** ContrastDialog: a decision that blocks the task. 28px corners. */
export function Dialog({ open, defaultOpen, onOpenChange, trigger, title, message, content, icon, actions }: DialogProps) {
  const scope = useContrastScope();
  const attrs = useScopeAttrs();
  return (
    <D.Root open={open} defaultOpen={defaultOpen} onOpenChange={onOpenChange}>
      {trigger && <D.Trigger asChild>{trigger}</D.Trigger>}
      <D.Portal container={scope.container ?? undefined}>
        <Overlay className={attrs.className} />
        <D.Content
          dir={attrs.dir}
          className={cn(
            attrs.className,
            "fixed top-1/2 left-1/2 z-50 flex w-[calc(100%-48px)] max-w-[560px] -translate-x-1/2 -translate-y-1/2 flex-col gap-lg rounded-dialog border border-[var(--border-floating)] bg-surface p-xl text-text-primary shadow-floating outline-none",
            "data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=open]:zoom-in-95 data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=closed]:zoom-out-95",
          )}
        >
          {icon && <Icon name={icon} size={32} />}
          <div className="flex flex-col gap-sm">
            <D.Title className="text-headline-small">{title}</D.Title>
            {message ? <D.Description className="text-body-medium text-text-secondary">{message}</D.Description> : <D.Description className="sr-only">{title}</D.Description>}
          </div>
          {content}
          {actions && <div className="flex flex-wrap items-center justify-end gap-sm pt-xs">{actions}</div>}
        </D.Content>
      </D.Portal>
    </D.Root>
  );
}

/** Wraps an action so it closes the dialog or sheet it sits in. */
export const DialogClose = D.Close;

/* ── Bottom sheet ─────────────────────────────────────────────────────── */

/** ContrastSheetHandle: the pill drag handle. */
export function SheetHandle() {
  return <span aria-hidden className="mx-auto mt-md mb-xs block h-[4px] w-[32px] rounded-full bg-border-strong" />;
}

export interface SheetProps {
  title: string;
  children: React.ReactNode;
  /** Sticky actions above a hairline. */
  actions?: React.ReactNode;
  /** Canvas background (fields inside flip to white). */
  canvas?: boolean;
  showHandle?: boolean;
  onClose?: () => void;
  className?: string;
  /** Use Radix's Title/Close (inside a BottomSheet). */
  radix?: boolean;
}

/** ContrastSheet: handle, header, scrolling content and sticky actions. Embeddable. */
export function Sheet({ title, children, actions, canvas, showHandle = true, onClose, className, radix }: SheetProps) {
  const Title = radix ? D.Title : "h2";
  const close = radix ? (
    <D.Close asChild>
      <IconButton icon="close" semanticLabel="Close" noTooltip />
    </D.Close>
  ) : onClose ? (
    <IconButton icon="close" semanticLabel="Close" onClick={onClose} noTooltip />
  ) : null;
  return (
    <div
      className={cn(
        "flex max-h-full flex-col rounded-t-dialog border border-b-0 border-[var(--border-floating)] text-text-primary",
        canvas ? "bg-canvas [--field-fill:var(--surface)]" : "bg-surface",
        className,
      )}
    >
      {showHandle && <SheetHandle />}
      <div className="flex min-h-[56px] items-center gap-sm ps-xl pe-sm">
        <Title className="flex-1 text-title-medium">{title}</Title>
        {close}
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto px-xl pb-xl">{children}</div>
      {actions && <div className="flex flex-col gap-sm border-t border-border-subtle px-xl pt-lg pb-xl">{actions}</div>}
    </div>
  );
}

export interface BottomSheetProps extends Omit<SheetProps, "radix" | "onClose"> {
  open?: boolean;
  defaultOpen?: boolean;
  onOpenChange?: (o: boolean) => void;
  trigger?: React.ReactNode;
  /** Hugs content up to this share of the screen (0.85). */
  maxHeightFactor?: number;
}

/** ContrastBottomSheet.show: a short sub-task in context; 28px top corners, scrolls inside beyond 85%. */
export function BottomSheet({ open, defaultOpen, onOpenChange, trigger, maxHeightFactor = 0.85, ...sheet }: BottomSheetProps) {
  const scope = useContrastScope();
  const attrs = useScopeAttrs();
  return (
    <D.Root open={open} defaultOpen={defaultOpen} onOpenChange={onOpenChange}>
      {trigger && <D.Trigger asChild>{trigger}</D.Trigger>}
      <D.Portal container={scope.container ?? undefined}>
        <Overlay className={attrs.className} />
        <D.Content
          dir={attrs.dir}
          aria-describedby={undefined}
          className={cn(
            attrs.className,
            "fixed inset-x-0 bottom-0 z-50 mx-auto flex w-full max-w-[640px] flex-col outline-none",
            "data-[state=open]:animate-in data-[state=open]:slide-in-from-bottom data-[state=closed]:animate-out data-[state=closed]:slide-out-to-bottom data-[state=open]:duration-300",
          )}
          style={{ maxHeight: `${maxHeightFactor * 100}%` }}
        >
          <Sheet {...sheet} radix className={cn("shadow-floating", sheet.className)} />
        </D.Content>
      </D.Portal>
    </D.Root>
  );
}

/* ── Result header ────────────────────────────────────────────────────── */

/** ContrastResultHeader: a status icon in a solid circle, a title and a line. */
export function ResultHeader({ title, message, status = "success", className }: { title: string; message?: string; status?: ContrastStatus; className?: string }) {
  return (
    <div role="status" className={cn("flex flex-col items-center gap-md text-center", className)}>
      <span className="flex size-[56px] items-center justify-center rounded-full bg-selected text-on-selected">
        <Icon name={statusMeta[status].icon} size={32} label={statusMeta[status].label} />
      </span>
      <h2 className="text-headline-small">{title}</h2>
      {message && <p className="text-body-medium text-text-secondary">{message}</p>}
    </div>
  );
}

/* ── Action footer ────────────────────────────────────────────────────── */

export interface ActionFooterProps {
  actionLabel: string;
  onAction?: () => void;
  totalLabel?: string;
  total?: string;
  original?: string;
  secondaryLabel?: string;
  onSecondary?: () => void;
  loading?: boolean;
  disabled?: boolean;
  className?: string;
}

/** ContrastActionFooter: the sticky checkout footer — total on the start, the primary pill on the end. */
export function ActionFooter({ actionLabel, onAction, totalLabel = "Total", total, original, secondaryLabel, onSecondary, loading, disabled, className }: ActionFooterProps) {
  return (
    <div className={cn("flex items-center gap-lg border-t border-border-subtle bg-surface px-lg pt-md pb-[max(12px,env(safe-area-inset-bottom))]", className)}>
      {total ? (
        <div className="flex min-w-0 flex-1 flex-col">
          <span className="text-body-small text-text-secondary">{totalLabel}</span>
          <span className="flex flex-wrap items-baseline gap-x-sm">
            <span className="tabular text-title-large">{total}</span>
            {original && (
              <s className="tabular text-body-small text-text-secondary">
                <span className="sr-only">Was </span>
                {original}
              </s>
            )}
          </span>
        </div>
      ) : (
        <span className="flex-1" />
      )}
      {secondaryLabel && <Button label={secondaryLabel} variant="tertiary" onClick={onSecondary} />}
      <Button label={actionLabel} size="large" loading={loading} disabled={disabled} onClick={onAction} className={!total ? "flex-1" : undefined} />
    </div>
  );
}

/* ── Progress, skeleton, empty ────────────────────────────────────────── */

/** ContrastProgressBar: determinate (0–1) or indeterminate (no value); optional label and percentage. */
export function ProgressBar({ value, label, className }: { value?: number; label?: string; className?: string }) {
  const pct = value === undefined ? undefined : Math.round(Math.min(1, Math.max(0, value)) * 100);
  return (
    <div className={cn("flex flex-col gap-sm", className)}>
      {label && (
        <div className="flex justify-between gap-md text-body-small">
          <span>{label}</span>
          {pct !== undefined && <span className="tabular text-text-secondary">{pct}%</span>}
        </div>
      )}
      <div
        role="progressbar"
        aria-label={label ?? "Progress"}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={pct}
        className="relative h-[4px] overflow-hidden rounded-full bg-border-subtle"
      >
        {pct !== undefined ? (
          <span className="absolute inset-y-0 start-0 rounded-full bg-selected transition-[width] duration-normal ease-standard" style={{ width: `${pct}%` }} />
        ) : (
          <span className="absolute inset-y-0 w-[40%] rounded-full bg-selected animate-[contrast-indeterminate_var(--motion-loop)_var(--ease-standard)_infinite] motion-reduce:animate-none motion-reduce:start-0 motion-reduce:w-full motion-reduce:opacity-40" />
        )}
      </div>
    </div>
  );
}

/** ContrastSkeleton: a placeholder that pulses gently (still under reduce motion). */
export function Skeleton({ width, height = 16, radius = 4, circle, className }: { width?: number | string; height?: number; radius?: number; circle?: boolean; className?: string }) {
  return (
    <span
      aria-hidden
      className={cn("block bg-skeleton animate-[contrast-pulse_var(--motion-loop)_var(--ease-standard)_infinite] motion-reduce:animate-none", className)}
      style={{ width: circle ? height : width ?? "100%", height, borderRadius: circle ? 9999 : radius }}
    />
  );
}

export type EmptyKind = "empty" | "error" | "offline" | "noResults";
const emptyIcon: Record<EmptyKind, ContrastIconName> = { empty: "empty", error: "error", offline: "offline", noResults: "search" };

/** ContrastEmptyState: a 48px icon, what is going on, why and what to do, one action. */
export function EmptyState({ title, message, kind = "empty", icon, actionLabel, onAction, className }: { title: string; message?: string; kind?: EmptyKind; icon?: ContrastIconName; actionLabel?: string; onAction?: () => void; className?: string }) {
  return (
    <div role={kind === "error" || kind === "offline" ? "alert" : "status"} className={cn("flex flex-col items-center gap-md px-xl py-xxxl text-center", className)}>
      <Icon name={icon ?? emptyIcon[kind]} size={48} />
      <h2 className="text-title-large">{title}</h2>
      {message && <p className="max-w-[360px] text-body-medium text-text-secondary">{message}</p>}
      {actionLabel && <Button label={actionLabel} onClick={onAction} className="mt-sm" icon={kind === "error" || kind === "offline" ? "refresh" : undefined} />}
    </div>
  );
}
