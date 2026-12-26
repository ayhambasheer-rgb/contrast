"use client";

import * as React from "react";
import { Checkbox as CB } from "radix-ui";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";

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

/** ContrastTable: a sunken header, hairline rows, optional selection; scrolls sideways when wide. */
export function Table({ columns, rows, sortColumnIndex, sortAscending = true, onSort, caption, className }: TableProps) {
  const selectable = rows.some((r) => r.onSelectChange);
  const box =
    "inline-flex size-[20px] items-center justify-center rounded-sm border-2 border-border-strong data-[state=checked]:border-selected data-[state=checked]:bg-selected data-[state=checked]:text-on-selected data-[state=indeterminate]:border-selected data-[state=indeterminate]:bg-selected data-[state=indeterminate]:text-on-selected";
  const all = rows.every((r) => r.selected) ? true : rows.some((r) => r.selected) ? "indeterminate" : false;
  return (
    <div className={cn("overflow-x-auto rounded-menu border border-border-subtle bg-surface", className)}>
      <table className="w-full border-collapse text-body-medium">
        {caption && <caption className="sr-only">{caption}</caption>}
        <thead className="bg-surface-sunken">
          <tr>
            {selectable && (
              <th className="w-[56px] border-b border-border-subtle ps-lg">
                <CB.Root
                  aria-label="Select all rows"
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
                    "h-[48px] whitespace-nowrap border-b border-border-subtle px-lg text-label-small uppercase tracking-[0.2px]",
                    c.numeric ? "text-end" : "text-start",
                    sorted ? "font-bold text-text-primary" : "text-text-secondary",
                  )}
                >
                  {onSort ? (
                    <button
                      type="button"
                      onClick={() => onSort(i, sorted ? !sortAscending : true)}
                      className={cn("state-layer -mx-sm inline-flex min-h-[40px] items-center gap-xs rounded-control px-sm uppercase", c.numeric && "flex-row-reverse")}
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
              className={cn("transition-colors duration-fast", r.selected ? "bg-surface-muted" : "hover:bg-surface-sunken")}
            >
              {selectable && (
                <td className="border-b border-border-subtle ps-lg last:border-0">
                  <CB.Root aria-label={`Select row ${ri + 1}`} checked={!!r.selected} onCheckedChange={(v) => r.onSelectChange?.(v === true)} className={box}>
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

/* ── Info row / key-value card ────────────────────────────────────────── */

/** ContrastInfoRow: one fact — label on the start side, value on the end; wraps at large text. */
export function InfoRow({ label, value, icon, emphasize, className }: { label: string; value: React.ReactNode; icon?: ContrastIconName; emphasize?: boolean; className?: string }) {
  return (
    <div className={cn("flex min-h-[48px] flex-wrap items-center gap-x-lg gap-y-xxs py-sm", className)}>
      <span className="flex min-w-0 flex-1 items-center gap-sm text-body-large text-text-secondary">
        {icon && <Icon name={icon} size={20} />}
        {label}
      </span>
      <span className={cn("tabular text-body-large", emphasize ? "font-bold" : "text-text-primary")}>{value}</span>
    </div>
  );
}

/** ContrastKeyValueCard: a card of label–value rows separated by hairlines. */
export function KeyValueCard({ rows, title, className }: { rows: [string, React.ReactNode][]; title?: string; className?: string }) {
  return (
    <section className={cn("rounded-card border border-border-subtle bg-surface px-lg py-sm", className)}>
      {title && <h3 className="border-b border-border-subtle py-md text-title-small">{title}</h3>}
      <dl>
        {rows.map(([k, v], i) => (
          <div key={k} className={cn("flex min-h-[48px] flex-wrap items-center justify-between gap-x-lg py-md", i < rows.length - 1 && "border-b border-border-subtle")}>
            <dt className="text-body-large text-text-secondary">{k}</dt>
            <dd className="tabular text-body-large">{v}</dd>
          </div>
        ))}
      </dl>
    </section>
  );
}

/* ── Price ────────────────────────────────────────────────────────────── */

/** ContrastPrice: a price, with an optional struck original and a unit; discount never by colour. */
export function Price({ amount, original, unit, large, className }: { amount: string; original?: string; unit?: string; large?: boolean; className?: string }) {
  return (
    <span className={cn("inline-flex flex-wrap items-baseline gap-x-sm", className)}>
      <span className={cn("tabular", large ? "text-headline-small" : "text-title-medium")}>
        {original && <span className="sr-only">Now </span>}
        {amount}
      </span>
      {unit && <span className="text-body-medium text-text-secondary">{unit}</span>}
      {original && (
        <s className="tabular text-body-medium text-text-secondary">
          <span className="sr-only">Was </span>
          {original}
        </s>
      )}
    </span>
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
              <span className={cn("text-title-small", !it.done && "font-medium")}>
                <span className="sr-only">{it.done ? "Done: " : "Upcoming: "}</span>
                {it.title}
              </span>
              {it.time && <span className="tabular text-body-small text-text-secondary">{it.time}</span>}
              {it.detail && <span className="text-body-medium text-text-secondary">{it.detail}</span>}
            </span>
          </li>
        );
      })}
    </ol>
  );
}
