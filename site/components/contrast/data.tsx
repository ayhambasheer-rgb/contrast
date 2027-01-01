"use client";

import * as React from "react";
import { Checkbox as CB } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { Button } from "./buttons";
import { Card } from "./containers";
import { QuantityStepper } from "./selection";
import { useWords } from "./scope";

/* ── Table ────────────────────────────────────────────────────────────── */

export interface Column {
  label: string;
  numeric?: boolean;
  tooltip?: string;
}
export interface DataRow {
  cells: React.ReactNode[];
  selected?: boolean;
  onSelectChange?: (v: boolean) => void;
}

export interface TableProps {
  columns: Column[];
  rows: DataRow[];
  sortColumnIndex?: number;
  sortAscending?: boolean;
  onSort?: (index: number, ascending: boolean) => void;
  caption?: string;
  className?: string;
}

/** ContrastTable: a neutral header, hairline rows, optional selection; scrolls sideways when wide. */
export function Table({ columns, rows, sortColumnIndex, sortAscending = true, onSort, caption, className }: TableProps) {
  const say = useWords();
  const selectable = rows.some((r) => r.onSelectChange);
  const box =
    "inline-flex size-[20px] items-center justify-center rounded-xs border-2 border-border-strong data-[state=checked]:border-border-selected data-[state=checked]:bg-surface-selected data-[state=indeterminate]:border-border-selected data-[state=indeterminate]:bg-surface-selected";
  const all = rows.every((r) => r.selected) ? true : rows.some((r) => r.selected) ? "indeterminate" : false;
  return (
    <div className={cn("overflow-x-auto rounded-container border border-border-subtle bg-surface", className)}>
      <table className="w-full border-collapse text-body-medium">
        {caption && <caption className="sr-only">{caption}</caption>}
        <thead className="bg-surface-sunken">
          <tr>
            {selectable && (
              <th className="w-[56px] border-b border-border-subtle ps-lg">
                <CB.Root
                  aria-label={say("Select all rows")}
                  checked={all}
                  onCheckedChange={(v) => rows.forEach((r) => r.onSelectChange?.(v === true))}
                  className={box}
                >
                  <CB.Indicator>
                    <Icon name={all === "indeterminate" ? "remove" : "check"} size={16} />
                  </CB.Indicator>
                </CB.Root>
              </th>
            )}
            {columns.map((c, i) => {
              const sorted = sortColumnIndex === i;
              return (
                <th
                  key={c.label}
                  scope="col"
                  title={c.tooltip}
                  aria-sort={sorted ? (sortAscending ? "ascending" : "descending") : undefined}
                  className={cn(
                    "h-[48px] whitespace-nowrap border-b border-border-subtle px-lg text-label-large font-bold text-text-primary",
                    c.numeric ? "text-end" : "text-start",
                  )}
                >
                  {onSort ? (
                    <button
                      type="button"
                      onClick={() => onSort(i, sorted ? !sortAscending : true)}
                      className={cn("state-layer -mx-sm inline-flex min-h-[40px] items-center gap-xs rounded-control px-sm", c.numeric && "flex-row-reverse")}
                    >
                      {c.label}
                      <Icon name={sorted ? (sortAscending ? "collapse" : "expand") : "sort"} size={16} className={sorted ? "" : "opacity-60"} />
                    </button>
                  ) : (
                    c.label
                  )}
                </th>
              );
            })}
          </tr>
        </thead>
        <tbody>
          {rows.map((r, ri) => (
            <tr
              key={ri}
              aria-selected={r.onSelectChange ? !!r.selected : undefined}
              className={cn("transition-colors duration-fast", r.selected && "bg-surface-selected")}
            >
              {selectable && (
                <td className="border-b border-border-subtle ps-lg last:border-0">
                  <CB.Root aria-label={say("Select row {n}", { n: ri + 1 })} checked={!!r.selected} onCheckedChange={(v) => r.onSelectChange?.(v === true)} className={box}>
                    <CB.Indicator>
                      <Icon name="check" size={16} />
                    </CB.Indicator>
                  </CB.Root>
                </td>
              )}
              {r.cells.map((cell, ci) => (
                <td
                  key={ci}
                  className={cn(
                    "h-[52px] whitespace-nowrap px-lg",
                    ri < rows.length - 1 && "border-b border-border-subtle",
                    columns[ci]?.numeric && "tabular text-end",
                  )}
                >
                  {cell}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/* ── Info row, summary row, key-value card ────────────────────────────── */

/** ContrastInfoRow: one fact — an icon, a small label and the value under it; `onClick` opens the thing it names. */
export function InfoRow({ label, value, icon, onClick, card, className }: { label: string; value: React.ReactNode; icon?: ContrastIconName; onClick?: () => void; card?: boolean; className?: string }) {
  const Comp: React.ElementType = onClick ? "button" : "div";
  return (
    <Comp
      type={onClick ? "button" : undefined}
      onClick={onClick}
      className={cn("flex w-full items-center gap-md py-md text-start text-text-primary", onClick && "state-layer rounded-container", card && "rounded-container bg-surface px-lg", className)}
    >
      {icon && <Icon name={icon} className="text-text-secondary" />}
      <span className="flex min-w-0 flex-1 flex-col">
        <span className="text-body-small text-text-secondary">{label}</span>
        <span className="tabular text-label-large">{value}</span>
      </span>
      {onClick && <Icon name="chevronForward" className="text-text-secondary" />}
    </Comp>
  );
}

/** ContrastSummaryRow: one line of a summary — label, value; the total is `emphasized`. */
export function SummaryRow({ label, value, caption, emphasized, className }: { label: string; value: React.ReactNode; caption?: string; emphasized?: boolean; className?: string }) {
  return (
    <div className={cn("flex items-baseline justify-between gap-md py-xs", className)}>
      <span className="flex min-w-0 flex-1 flex-col">
        <span className={emphasized ? "text-label-large" : "text-body-medium"}>{label}</span>
        {caption && <span className="text-body-small text-text-secondary">{caption}</span>}
      </span>
      <span className={cn("tabular max-w-[60%] text-end", emphasized ? "text-title-medium font-bold" : "text-body-medium")}>{value}</span>
    </div>
  );
}

/** ContrastKeyValueCard: a card of label–value facts, with an optional Edit and footer. */
export function KeyValueCard({ rows, title, onEdit, editLabel = "Edit", footer, className }: { rows: [string, React.ReactNode][]; title?: string; onEdit?: () => void; editLabel?: string; footer?: React.ReactNode; className?: string }) {
  const say = useWords();
  return (
    <Card padding="none" className={className}>
      <div className="px-lg py-md">
        {(title || onEdit) && (
          <div className="flex min-h-[48px] items-center justify-between gap-md">
            <h3 className="text-title-medium font-bold">{title}</h3>
            {onEdit && <Button label={say(editLabel)} semanticLabel={title ? `${say(editLabel)}: ${title}` : undefined} variant="tertiary" onClick={onEdit} />}
          </div>
        )}
        <div>
          {rows.map(([k, v]) => (
            <SummaryRow key={k} label={k} value={v} />
          ))}
        </div>
        {footer && <div className="mt-md border-t border-border-subtle pt-md">{footer}</div>}
      </div>
    </Card>
  );
}

/* ── Price, cart line ─────────────────────────────────────────────────── */

/** ContrastPrice: a price, with an optional struck original, a unit and a "from"; discount never by colour. */
export function Price({ amount, original, unit, from, large, className }: { amount: string; original?: string; unit?: string; from?: string; large?: boolean; className?: string }) {
  const say = useWords();
  return (
    <span className={cn("inline-flex flex-wrap items-center gap-x-sm", className)}>
      {from && <span className="text-body-small text-text-secondary">{from}</span>}
      <span className={cn("tabular", large ? "text-title-large" : "text-label-large font-bold")}>
        {original && <span className="sr-only">{say("Now")} </span>}
        {amount}
      </span>
      {unit && <span className="text-body-small text-text-secondary">{unit}</span>}
      {original && (
        <s className="tabular text-body-small text-text-secondary">
          <span className="sr-only">{say("Was")} </span>
          {original}
        </s>
      )}
    </span>
  );
}

export interface CartLineProps {
  title: string;
  /** The line's price for this quantity, already formatted. */
  price: string;
  quantity: number;
  onQuantityChange: (q: number) => void;
  /** Called once the line has collapsed. */
  onRemove: () => void;
  /** The product photo. */
  image?: React.ReactNode;
  /** The chosen option ("Large, black"). */
  variant?: string;
  original?: string;
  maxQuantity?: number;
  className?: string;
}

/** ContrastCartLine: one line of a basket; the last minus is a bin that collapses the line, then removes it. */
export function CartLine({ title, price, quantity, onQuantityChange, onRemove, image, variant, original, maxQuantity = 9, className }: CartLineProps) {
  const [leaving, setLeaving] = React.useState(false);
  const remove = () => {
    if (leaving) return;
    setLeaving(true);
    const ms = window.matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 200;
    setTimeout(onRemove, ms);
  };
  return (
    <div inert={leaving} className={cn("grid transition-[grid-template-rows,opacity] duration-quick ease-exit", leaving ? "grid-rows-[0fr] opacity-0" : "grid-rows-[1fr]", className)}>
      <div className="min-h-0 overflow-hidden">
        <div className="flex items-start gap-md py-md">
          <span className="relative inline-flex size-[72px] shrink-0 items-center justify-center overflow-hidden rounded-container border border-border-subtle bg-[var(--field-fill,var(--surface))] text-text-secondary">
            {image ?? <Icon name="image" />}
          </span>
          <div className="flex min-w-0 flex-1 flex-col">
            <p className="line-clamp-2 text-label-large">{title}</p>
            {variant && <p className="text-body-small text-text-secondary">{variant}</p>}
            <div className="mt-xs flex items-center justify-between gap-sm">
              <Price amount={price} original={original} />
              <QuantityStepper value={quantity} max={maxQuantity} semanticLabel={title} onValueChange={(q) => (q === 0 ? remove() : onQuantityChange(q))} className="-me-xs shrink-0" />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

/* ── Facts, meters, inclusions ────────────────────────────────────────── */

export interface Fact {
  icon: ContrastIconName;
  value: string;
  label: string;
}

/** ContrastFactsGrid: three or six key facts as equal tiles. */
export function FactsGrid({ facts, className }: { facts: Fact[]; className?: string }) {
  return (
    <dl className={cn("grid grid-cols-3 gap-sm", className)}>
      {facts.map((f) => (
        <div key={f.label} className="flex flex-col items-center rounded-container bg-[var(--field-fill,var(--surface))] px-sm py-lg text-center">
          <Icon name={f.icon} className="mb-sm" />
          <dd className="text-label-large">{f.value}</dd>
          <dt className="text-body-small text-text-secondary">{f.label}</dt>
        </div>
      ))}
    </dl>
  );
}

/** ContrastMeterRow: a share of a whole — a label, a 6px bar and its reading. */
export function MeterRow({ label, value, reading, showReading = true, labelWidth, semanticLabel, className }: { label: string; value: number; reading?: string; showReading?: boolean; labelWidth?: number; semanticLabel?: string; className?: string }) {
  const v = Math.min(1, Math.max(0, value));
  const figure = reading ?? `${Math.round(v * 100)}%`;
  return (
    <div role="meter" aria-label={semanticLabel ?? label} aria-valuemin={0} aria-valuemax={100} aria-valuenow={Math.round(v * 100)} aria-valuetext={figure} className={cn("flex items-center gap-sm py-xxs", className)}>
      <span className="tabular text-label-large" style={{ minWidth: labelWidth }}>
        {label}
      </span>
      <span className="relative h-[6px] flex-1 overflow-hidden rounded-full bg-border-subtle">
        <span className="absolute inset-y-0 start-0 bg-selected" style={{ width: `${v * 100}%` }} />
      </span>
      {showReading && <span className="tabular text-label-large text-text-secondary">{figure}</span>}
    </div>
  );
}

/** ContrastLevelMeter: a named level out of a few; the name is written out, never the bars alone. */
export function LevelMeter({ label, level, levels, note, icon, className }: { label: string; level: number; levels: string[]; note?: string; icon?: ContrastIconName; className?: string }) {
  const say = useWords();
  return (
    <div className={cn("flex flex-col gap-xs", className)}>
      <div className="flex items-center gap-sm">
        {icon && <Icon name={icon} size={20} />}
        <span className="flex-1 text-body-small text-text-secondary">{label}</span>
        <span className="text-label-large">{levels[level - 1]}</span>
      </div>
      <div role="img" aria-label={say("{n} of {count}", { n: level, count: levels.length })} className="flex gap-xs">
        {levels.map((l, i) => (
          <span key={l} className={cn("h-[6px] flex-1 rounded-full", i < level ? "bg-selected" : "bg-border-subtle")} />
        ))}
      </div>
      {note && <p className="text-body-small text-text-secondary">{note}</p>}
    </div>
  );
}

/** ContrastInclusionList: what a price covers and what it does not. */
export function InclusionList({ included, excluded = [], title = "Included", excludedTitle = "Not included", className }: { included: string[]; excluded?: string[]; title?: string; excludedTitle?: string; className?: string }) {
  const block = (heading: string, items: string[], yes: boolean) => (
    <section>
      <h3 className="mb-md text-title-medium font-bold">{heading}</h3>
      <ul className="flex flex-col gap-sm">
        {items.map((t) => (
          <li key={t} className={cn("flex items-start gap-sm text-body-medium", !yes && "text-text-secondary")}>
            <span aria-hidden className={cn("inline-flex size-[20px] shrink-0 items-center justify-center rounded-full", yes ? "bg-surface-inverse text-on-surface-inverse" : "bg-[var(--field-fill,var(--surface))]")}>
              <Icon name={yes ? "check" : "close"} size={12} />
            </span>
            {t}
          </li>
        ))}
      </ul>
    </section>
  );
  return (
    <div className={cn("flex flex-col gap-lg", className)}>
      {block(title, included, true)}
      {excluded.length > 0 && block(excludedTitle, excluded, false)}
    </div>
  );
}

/* ── Timeline ─────────────────────────────────────────────────────────── */

export interface TimelineItem {
  title: string;
  time?: string;
  detail?: string;
  done?: boolean;
}

/** ContrastTimeline: solid dots for done stops, rings for upcoming — the state is also spoken. */
export function Timeline({ items, className }: { items: TimelineItem[]; className?: string }) {
  const say = useWords();
  return (
    <ol className={cn("flex flex-col", className)}>
      {items.map((it, i) => {
        const last = i === items.length - 1;
        return (
          <li key={i} className="relative flex gap-lg pb-lg last:pb-0">
            <span aria-hidden className="relative flex w-[16px] shrink-0 justify-center">
              <span
                className={cn(
                  "z-10 mt-[4px] size-[14px] rounded-full border-2",
                  it.done ? "border-selected bg-selected" : "border-border-strong bg-canvas",
                )}
              />
              {!last && (
                <span className={cn("absolute top-[18px] bottom-[-16px] w-[2px]", it.done && items[i + 1]?.done ? "bg-selected" : "bg-border-subtle")} />
              )}
            </span>
            <span className="flex min-w-0 flex-col gap-xxs pb-xs">
              <span className={cn("text-label-large", it.done && "font-bold")}>
                <span className="sr-only">{say(it.done ? "Done" : "Upcoming")}: </span>
                {it.title}
              </span>
              {it.time && <span className="tabular text-body-small text-text-secondary">{it.time}</span>}
              {it.detail && <span className="text-body-small text-text-secondary">{it.detail}</span>}
            </span>
          </li>
        );
      })}
    </ol>
  );
}
