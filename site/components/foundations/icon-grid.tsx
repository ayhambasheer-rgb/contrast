"use client";

import * as React from "react";
import { Icon, SearchField, contrastIcons, type ContrastIconName } from "@/components/contrast";
import { cn } from "@/lib/utils";
import { copyText } from "@/lib/site";

/** The ContrastIcons semantic set: search, and click to copy the Dart name. */
export function IconGrid() {
  const [q, setQ] = React.useState("");
  const [copied, setCopied] = React.useState<string | null>(null);
  const all = Object.values(contrastIcons);
  const list = all.filter((i) => `${i.name} ${i.glyph} ${i.doc}`.toLowerCase().includes(q.toLowerCase()));
  return (
    <div className="flex flex-col gap-lg">
      <SearchField hint={`Search ${all.length} icons`} value={q} onChange={setQ} className="max-w-[420px]" />
      <p aria-live="polite" className="text-body-small text-text-secondary">
        {copied ? `Copied ContrastIcons.${copied}` : `${list.length} ${list.length === 1 ? "icon" : "icons"}`}
      </p>
      <ul className="grid grid-cols-2 gap-sm sm:grid-cols-3 md:grid-cols-4">
        {list.map((i) => (
          <li key={i.name}>
            <button
              type="button"
              title={i.doc}
              onClick={() => {
                void copyText(`ContrastIcons.${i.name}`);
                setCopied(i.name);
                setTimeout(() => setCopied(null), 1500);
              }}
              className={cn(
                "state-layer flex w-full flex-col items-center gap-sm rounded-card border bg-surface px-sm py-lg text-center",
                copied === i.name ? "border-2 border-border-selected" : "border-border-subtle",
              )}
            >
              <Icon name={i.name as ContrastIconName} />
              <span className="font-mono text-[12px] font-semibold">{i.name}</span>
              <span className="text-[11px] text-text-secondary">
                {i.filled ? "filled · " : ""}
                {i.directional ? "mirrors in RTL" : i.glyph.replace("strokeRounded", "")}
              </span>
            </button>
          </li>
        ))}
      </ul>
    </div>
  );
}
