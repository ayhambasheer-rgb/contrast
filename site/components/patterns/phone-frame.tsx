"use client";

import * as React from "react";
import { ContrastScope, ToastProvider, SegmentedControl } from "@/components/contrast";
import { cn } from "@/lib/utils";

function StatusBar() {
  return (
    <div aria-hidden className="flex h-[44px] shrink-0 items-center justify-between bg-canvas px-xl text-label-medium tabular text-text-primary" dir="ltr">
      <span className="font-semibold">9:41</span>
      <span className="flex items-center gap-xs">
        <span className="flex items-end gap-[2px]">
          {[4, 6, 8, 10].map((h) => (
            <span key={h} className="w-[3px] rounded-[1px] bg-text-primary" style={{ height: h }} />
          ))}
        </span>
        <span className="relative ms-xs h-[11px] w-[22px] rounded-[3px] border border-text-primary p-[1px]">
          <span className="block h-full w-[70%] rounded-[1px] bg-text-primary" />
        </span>
      </span>
    </div>
  );
}

/** A 393×852 phone screen: its own theme, direction and overlay container. */
export function PhoneScreen({ theme, dir, children, className, label, style }: { theme: "light" | "dark"; dir: "ltr" | "rtl"; children: React.ReactNode; className?: string; label?: string; /** Role overrides (Contrast Studio). */ style?: React.CSSProperties }) {
  const [el, setEl] = React.useState<HTMLDivElement | null>(null);
  return (
    <div className={cn("w-fit shrink-0 rounded-[48px] bg-[#000] p-[10px] shadow-[0_0_0_1px_var(--border-subtle)]", className)} role="group" aria-label={label}>
      <ContrastScope
        theme={theme}
        dir={dir}
        container={el}
        style={style}
        className="relative flex h-[852px] w-[393px] flex-col overflow-hidden rounded-[38px] bg-canvas text-text-primary [transform:translateZ(0)]"
      >
        <div ref={setEl} className="contents" />
        <StatusBar />
        <ToastProvider className="bottom-[96px]">
          <div className="relative flex min-h-0 flex-1 flex-col">{children}</div>
        </ToastProvider>
        <span aria-hidden className="pointer-events-none absolute bottom-[8px] left-1/2 z-50 h-[5px] w-[134px] -translate-x-1/2 rounded-full bg-text-primary opacity-80" />
      </ContrastScope>
    </div>
  );
}

/** An interactive phone with theme and direction switches, plus the four-way matrix. */
export function PatternPreview({ render, name }: { render: () => React.ReactNode; name: string }) {
  const [theme, setTheme] = React.useState<"light" | "dark">("light");
  const [dir, setDir] = React.useState<"ltr" | "rtl">("ltr");
  return (
    <div className="flex flex-col gap-xl">
      <div className="flex flex-wrap items-center gap-md">
        <SegmentedControl label="Theme" expand={false} value={theme} onValueChange={setTheme} segments={[{ value: "light", label: "Light" }, { value: "dark", label: "Dark" }]} />
        <SegmentedControl label="Direction" expand={false} value={dir} onValueChange={setDir} segments={[{ value: "ltr", label: "LTR" }, { value: "rtl", label: "RTL" }]} />
      </div>
      <div className="flex justify-center overflow-x-auto rounded-card border border-border-subtle bg-surface-muted px-sm py-xl sm:px-lg sm:py-xxl">
        <PhoneScreen theme={theme} dir={dir} label={`${name}, ${theme}, ${dir.toUpperCase()}`} className="max-sm:[zoom:0.8]">
          {render()}
        </PhoneScreen>
      </div>
      <div>
        <h2 id="matrix" data-toc className="scroll-mt-24 border-b border-border-subtle pb-sm text-headline-small">Light, dark, LTR, RTL</h2>
        <div className="mt-lg grid grid-cols-2 gap-md lg:grid-cols-4">
          {(
            [
              ["light", "ltr"],
              ["dark", "ltr"],
              ["light", "rtl"],
              ["dark", "rtl"],
            ] as const
          ).map(([t, d]) => (
            <figure key={t + d} className="flex flex-col items-center gap-sm">
              <div className="h-[366px] w-[173px] overflow-hidden" inert>
                <div className="w-[413px] origin-top-left scale-[0.42] rtl:origin-top-right">
                  <PhoneScreen theme={t} dir={d}>{render()}</PhoneScreen>
                </div>
              </div>
              <figcaption className="text-label-medium text-text-secondary">
                {t === "light" ? "Light" : "Dark"} · {d.toUpperCase()}
              </figcaption>
            </figure>
          ))}
        </div>
      </div>
    </div>
  );
}
