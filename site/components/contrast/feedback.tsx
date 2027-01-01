"use client";

import * as React from "react";
import { Dialog as D } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, statusMeta, type ContrastIconName, type ContrastStatus } from "./icon";
import { Button, IconButton } from "./buttons";
import { Card, IconBubble } from "./containers";
import { slotted, useContrastScope, useScopeAttrs, useWords } from "./scope";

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
  const say = useWords();
  const meta = statusMeta[status];
  const isError = status === "error";
  return (
    <div
      role={isError ? "alert" : "status"}
      className={cn(
        "on-surface flex overflow-hidden rounded-container bg-surface text-text-primary",
        meta.strong ? "border-2 border-border-selected" : "border border-border-subtle",
        className,
      )}
    >
      {isError && <span aria-hidden className="w-[4px] shrink-0 bg-status" />}
      <div className="flex flex-1 items-start gap-sm py-md ps-md pe-xs">
        <Icon name={meta.icon} size={20} className="text-status" />
        <div className="flex min-w-0 flex-1 flex-col items-start pe-sm">
          <span className="sr-only">{say(meta.label)}: </span>
          {title && <p className={cn("text-label-large", isError && "font-bold")}>{title}</p>}
          <p className="text-body-small">{message}</p>
          {actionLabel && <Button label={actionLabel} onClick={onAction} variant="secondary" size="small" className="mt-sm" />}
        </div>
        {onDismiss && <IconButton icon="close" semanticLabel={say("Dismiss")} onClick={onDismiss} className="-my-xs" noTooltip />}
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
  /** ms: 3000 by default, 5000 with an action. */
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
    const ms = t.duration ?? (t.actionLabel ? 5000 : 3000);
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

/** The toast surface: inverse fill, 4px corners, status icon, one line, optional Undo. */
export function ToastView({ message, status, actionLabel, onAction, onClose, className }: ToastOptions & { onClose?: () => void; className?: string }) {
  const say = useWords();
  return (
    <div
      role="status"
      className={cn(
        "pointer-events-auto flex min-h-[48px] w-full max-w-[600px] items-center gap-md rounded-toast bg-surface-inverse py-xs ps-lg pe-xs text-on-surface-inverse shadow-floating",
        "animate-[contrast-toast-in_var(--motion-slow)_var(--ease-enter)]",
        !actionLabel && "pe-lg",
        className,
      )}
    >
      {status && <Icon name={statusMeta[status].icon} size={20} />}
      {status && <span className="sr-only">{say(statusMeta[status].label)}: </span>}
      <span className="flex-1 py-sm text-body-medium">{message}</span>
      {actionLabel && (
        <button
          type="button"
          onClick={() => {
            onAction?.();
            onClose?.();
          }}
          className="state-layer min-h-[48px] shrink-0 rounded-control px-md text-label-large"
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

/**
 * Puts the keyboard back where it was when a dialog opened without a trigger
 * closes. Radix only knows the way back to a trigger. If what opened it is
 * gone, focus stays where the page has put it.
 */
function useReturnFocus(hasTrigger: boolean) {
  const opener = React.useRef<Element | null>(null);
  return {
    onOpenAutoFocus: () => {
      opener.current = document.activeElement;
    },
    onCloseAutoFocus: (e: Event) => {
      if (hasTrigger) return;
      e.preventDefault();
      if (opener.current instanceof HTMLElement && opener.current.isConnected) opener.current.focus();
    },
  };
}

/** ContrastDialog: a decision that blocks the task. 28px corners. */
export function Dialog({ open, defaultOpen, onOpenChange, trigger, title, message, content, icon, actions }: DialogProps) {
  const scope = useContrastScope();
  const attrs = useScopeAttrs();
  const returnFocus = useReturnFocus(!!trigger);
  return (
    <D.Root open={open} defaultOpen={defaultOpen} onOpenChange={onOpenChange}>
      {trigger && <D.Trigger {...slotted}>{trigger}</D.Trigger>}
      <D.Portal container={scope.container ?? undefined}>
        <Overlay className={attrs.className} />
        <D.Content
          {...returnFocus}
          dir={attrs.dir}
          className={cn(
            attrs.className,
            "on-surface fixed top-1/2 left-1/2 z-50 flex w-[calc(100%-48px)] max-w-[560px] -translate-x-1/2 -translate-y-1/2 flex-col gap-lg rounded-dialog border border-[var(--border-floating)] bg-surface p-xl text-text-primary shadow-floating outline-none",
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
export function SheetHandle({ onPhoto }: { onPhoto?: boolean }) {
  return <span aria-hidden className={cn("mx-auto mt-lg mb-sm block h-[4px] w-[32px] rounded-full", onPhoto ? "bg-white" : "bg-text-secondary opacity-[var(--opacity-inactive)]")} />;
}

export interface SheetHeaderProps {
  title: string;
  /** A line under the title, when it carries a fact. */
  subtitle?: string;
  /** plain, lead (an avatar beside the title), centered (an icon in a circle) or photo (full-bleed). */
  form?: "plain" | "lead" | "centered" | "photo";
  /** Plain: shows a back button before the title. */
  onBack?: () => void;
  /** Plain: a text action before the close button ("Clear all"). */
  actionLabel?: string;
  onAction?: () => void;
  /** Plain: pinned under the title (a search field). */
  bottom?: React.ReactNode;
  /** Lead: the avatar or thumbnail. */
  leading?: React.ReactNode;
  /** Lead and photo: one more fact (a rating, a price). */
  detail?: React.ReactNode;
  /** Centered: the glyph. */
  icon?: ContrastIconName;
  /** Photo: the picture. */
  media?: React.ReactNode;
}

/** ContrastSheetHeader: the top of a sheet — one component, one form per kind of content. */
export function SheetHeader({ title, subtitle, form = "plain", onBack, actionLabel, onAction, bottom, leading, detail, icon = "info", media, close, photoClose, radix, showHandle }: SheetHeaderProps & { close?: React.ReactNode; photoClose?: React.ReactNode; radix?: boolean; showHandle?: boolean }) {
  const say = useWords();
  const Title = radix ? D.Title : "h2";
  const handle = showHandle ? <SheetHandle /> : null;
  const words = (centered?: boolean) => (
    <div className={cn("flex min-w-0 flex-1 flex-col gap-xxs", centered && "items-center text-center")}>
      <Title className="text-title-large">{title}</Title>
      {subtitle && <p className={cn(centered ? "text-body-medium" : "text-body-small", "text-text-secondary")}>{subtitle}</p>}
    </div>
  );
  if (form === "centered") {
    return (
      <div className="relative">
        {handle}
        <div className="flex flex-col items-center gap-md px-xl pt-sm pb-lg">
          <IconBubble icon={icon} size={72} iconSize={28} />
          {words(true)}
        </div>
        {close && <div className="absolute end-xs top-sm">{close}</div>}
      </div>
    );
  }
  if (form === "photo") {
    return (
      <div>
        <div className="relative h-[200px] overflow-hidden rounded-t-dialog">
          {media}
          <div className="absolute inset-x-0 top-0 h-[72px] bg-linear-to-b from-black/45 to-transparent">
            <SheetHandle onPhoto />
          </div>
          {photoClose && <div className="absolute end-sm top-sm">{photoClose}</div>}
        </div>
        <div className="flex items-start gap-md px-lg pt-lg pb-sm">
          {words()}
          {detail}
        </div>
      </div>
    );
  }
  return (
    <div>
      {handle}
      <div className={cn("flex min-h-[48px] items-center gap-xs pb-sm pe-xs", onBack && form === "plain" ? "ps-xs" : "ps-lg")}>
        {form === "plain" && onBack && <IconButton icon="back" semanticLabel={say("Back")} onClick={onBack} noTooltip />}
        {form === "lead" && <span className="me-sm inline-flex size-[56px] shrink-0 items-center justify-center overflow-hidden rounded-container">{leading}</span>}
        <div className="flex min-w-0 flex-1 flex-col gap-xs">
          {words()}
          {form === "lead" && detail}
        </div>
        {actionLabel && <Button label={actionLabel} variant="tertiary" onClick={onAction} />}
        {close}
      </div>
      {bottom && <div className="px-lg pb-sm">{bottom}</div>}
    </div>
  );
}

export interface SheetProps {
  /** The title of a plain header. */
  title?: string;
  /** A header of another form (give this or `title`). */
  header?: SheetHeaderProps;
  children?: React.ReactNode;
  /** Sticky actions, the primary first. */
  actions?: React.ReactNode;
  /** Canvas background, so white rows and cards read on it. */
  canvas?: boolean;
  showHandle?: boolean;
  onClose?: () => void;
  className?: string;
  /** Use Radix's Title/Close (inside a BottomSheet). */
  radix?: boolean;
}

/** ContrastSheet: handle, header, scrolling content and sticky actions. Embeddable. */
export function Sheet({ title, header, children, actions, canvas, showHandle = true, onClose, className, radix }: SheetProps) {
  const say = useWords();
  const close = (onPhoto: boolean) => {
    const button = <IconButton icon="close" semanticLabel={say("Close")} onClick={radix ? undefined : onClose} variant={onPhoto ? "surface" : "standard"} onImage={onPhoto} noTooltip />;
    return radix ? <D.Close {...slotted}>{button}</D.Close> : onClose ? button : null;
  };
  return (
    <div
      className={cn(
        "flex max-h-full flex-col rounded-t-dialog border border-b-0 border-[var(--border-floating)] text-text-primary",
        canvas ? "on-canvas bg-canvas" : "on-surface bg-surface",
        className,
      )}
    >
      <SheetHeader {...(header ?? { title: title ?? "" })} close={close(false)} photoClose={close(true)} radix={radix} showHandle={showHandle} />
      <div className={cn("min-h-0 flex-1 overflow-y-auto px-lg pt-sm", !actions && "pb-lg")}>{children}</div>
      {actions && <div className="flex flex-col gap-sm p-lg">{actions}</div>}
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
  const returnFocus = useReturnFocus(!!trigger);
  return (
    <D.Root open={open} defaultOpen={defaultOpen} onOpenChange={onOpenChange}>
      {trigger && <D.Trigger {...slotted}>{trigger}</D.Trigger>}
      <D.Portal container={scope.container ?? undefined}>
        <Overlay className={attrs.className} />
        <D.Content
          {...returnFocus}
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

/** ContrastResultHeader: an 80px mark that settles once, a title, a number to keep and a line. */
export function ResultHeader({ title, message, reference, status = "success", className }: { title: string; message?: string; reference?: [label: string, value: string]; status?: ContrastStatus; className?: string }) {
  const say = useWords();
  return (
    <div role="status" className={cn("flex flex-col items-center text-center", className)}>
      <span className="flex size-[80px] animate-[contrast-settle_var(--motion-slow)_var(--ease-enter)] items-center justify-center rounded-full bg-surface-inverse text-on-surface-inverse motion-reduce:animate-none">
        <Icon name={status === "success" ? "check" : statusMeta[status].icon} size={44} label={say(statusMeta[status].label)} />
      </span>
      <h2 className="mt-lg text-headline-medium">{title}</h2>
      {reference && (
        <p className="mt-xs text-body-medium text-text-secondary">
          {reference[0]} <bdi className="ms-xs text-label-large text-text-primary">{reference[1]}</bdi>
        </p>
      )}
      {message && <p className="mt-sm text-body-medium text-text-secondary">{message}</p>}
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

/** ContrastActionFooter: the docked checkout footer — the total on one line, a full-width button, a text action. */
export function ActionFooter({ actionLabel, onAction, totalLabel = "Total", total, original, secondaryLabel, onSecondary, loading, disabled, className }: ActionFooterProps) {
  const say = useWords();
  return (
    <div className={cn("on-surface flex flex-col border-t border-border-subtle bg-surface px-lg pt-md pb-[max(8px,env(safe-area-inset-bottom))]", className)}>
      {total && (
        <div className="flex flex-wrap items-baseline justify-between gap-x-md pb-md">
          <span className="text-label-large">{say(totalLabel)}</span>
          <span className="flex items-baseline gap-sm">
            {original && (
              <s className="tabular text-body-small text-text-secondary">
                <span className="sr-only">{say("Was")} </span>
                {original}
              </s>
            )}
            <span className="tabular text-title-medium font-bold">{total}</span>
          </span>
        </div>
      )}
      <Button label={actionLabel} loading={loading} disabled={disabled} onClick={onAction} expand />
      {secondaryLabel && <Button label={secondaryLabel} variant="tertiary" onClick={onSecondary} className="self-center" />}
    </div>
  );
}

/* ── Progress, skeleton, empty ────────────────────────────────────────── */

/** ContrastProgressBar: determinate (0–1) or indeterminate (no value); optional label and percentage. */
export function ProgressBar({ value, label, className }: { value?: number; label?: string; className?: string }) {
  const say = useWords();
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
        aria-label={label ?? say("Progress")}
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

/** ContrastSkeleton: one flat, still tone — a loading screen paints once and rests. */
export function Skeleton({ width, height = 16, radius = 12, circle, className }: { width?: number | string; height?: number; radius?: number; circle?: boolean; className?: string }) {
  return <span aria-hidden className={cn("block bg-skeleton", className)} style={{ width: circle ? height : width ?? "100%", height, borderRadius: circle ? 9999 : radius }} />;
}

export type EmptyKind = "empty" | "error" | "offline" | "noResults";
const emptyIcon: Record<EmptyKind, ContrastIconName> = { empty: "empty", error: "error", offline: "offline", noResults: "search" };

/** ContrastEmptyState: a card with an icon in a circle, what is going on, why and what to do, and one action. */
export function EmptyState({ title, message, kind = "empty", icon, actionLabel, onAction, className }: { title: string; message?: string; kind?: EmptyKind; icon?: ContrastIconName; actionLabel?: string; onAction?: () => void; className?: string }) {
  return (
    <Card padding="none" role={kind === "error" || kind === "offline" ? "alert" : "status"} className={className}>
      <div className="flex flex-col items-center px-lg pt-xxl pb-lg text-center">
        <IconBubble icon={icon ?? emptyIcon[kind]} size={64} iconSize={28} />
        <h2 className="mt-lg text-title-medium font-bold">{title}</h2>
        {message && <p className="mt-xs text-body-medium text-text-secondary">{message}</p>}
        {actionLabel && <Button label={actionLabel} onClick={onAction} expand className="mt-xl" icon={kind === "error" || kind === "offline" ? "refresh" : undefined} />}
      </div>
    </Card>
  );
}
