"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon, type ContrastIconName } from "./icon";
import { Tag } from "./labels";
import { Button } from "./buttons";
import { useWords } from "./scope";

/** Ticket geometry (ContrastTicketMetrics). */
export const ticketMetrics = { notch: 10, inset: 24, dash: 4, codeSize: 72, stubCodeSize: 56, radius: 20 };

/* ── Shape ─────────────────────────────────────────────────────────────── */

function useTicketPath(axis: "horizontal" | "vertical") {
  const wrap = React.useRef<HTMLDivElement>(null);
  const seam = React.useRef<HTMLDivElement>(null);
  const [d, setD] = React.useState<string | null>(null);
  const [size, setSize] = React.useState({ w: 0, h: 0 });
  React.useLayoutEffect(() => {
    const el = wrap.current;
    const s = seam.current;
    if (!el || !s) return;
    const update = () => {
      // Layout sizes (not getBoundingClientRect), so zoom and transforms
      // on ancestors (scaled previews) never skew the outline.
      const w = el.offsetWidth;
      const h = el.offsetHeight;
      const R = ticketMetrics.radius;
      const n = ticketMetrics.notch;
      const o = 0.5; // half the hairline, so the stroke sits inside
      let p: string;
      if (axis === "horizontal") {
        const y = s.offsetTop + s.offsetHeight / 2;
        p = `M${R},${o} H${w - R} A${R - o},${R - o} 0 0 1 ${w - o},${R} V${y - n} A${n},${n} 0 0 0 ${w - o},${y + n} V${h - R} A${R - o},${R - o} 0 0 1 ${w - R},${h - o} H${R} A${R - o},${R - o} 0 0 1 ${o},${h - R} V${y + n} A${n},${n} 0 0 0 ${o},${y - n} V${R} A${R - o},${R - o} 0 0 1 ${R},${o} Z`;
      } else {
        const x = s.offsetLeft + s.offsetWidth / 2;
        p = `M${R},${o} H${x - n} A${n},${n} 0 0 0 ${x + n},${o} H${w - R} A${R - o},${R - o} 0 0 1 ${w - o},${R} V${h - R} A${R - o},${R - o} 0 0 1 ${w - R},${h - o} H${x + n} A${n},${n} 0 0 0 ${x - n},${h - o} H${R} A${R - o},${R - o} 0 0 1 ${o},${h - R} V${R} A${R - o},${R - o} 0 0 1 ${R},${o} Z`;
      }
      setSize({ w, h });
      setD(p);
    };
    update();
    const ro = new ResizeObserver(update);
    ro.observe(el);
    return () => ro.disconnect();
  }, [axis]);
  const shape = d ? (
    <svg aria-hidden className="pointer-events-none absolute inset-0 overflow-visible" width={size.w} height={size.h}>
      <path d={d} fill="var(--surface)" stroke="var(--border-subtle)" strokeWidth={1} />
    </svg>
  ) : null;
  return { wrap, seam, shape, ready: !!d };
}

function Pressable({ onClick, label, className, children, ...rest }: { onClick?: () => void; label?: string; className?: string; children: React.ReactNode } & React.HTMLAttributes<HTMLDivElement>) {
  return (
    <div
      role={onClick ? "button" : "group"}
      tabIndex={onClick ? 0 : undefined}
      aria-label={label}
      onClick={onClick}
      onKeyDown={(e) => {
        if (onClick && (e.key === "Enter" || e.key === " ")) {
          e.preventDefault();
          onClick();
        }
      }}
      className={cn("relative rounded-card", onClick && "cursor-pointer transition-transform duration-fast active:scale-[0.99]", className)}
      {...rest}
    >
      {children}
    </div>
  );
}

const dashesH = "h-px bg-[repeating-linear-gradient(to_right,var(--border-strong)_0_4px,transparent_4px_8px)]";
const dashesV = "w-px bg-[repeating-linear-gradient(to_bottom,var(--border-strong)_0_4px,transparent_4px_8px)]";

export interface TicketProps {
  /** What it is: header, route, facts. */
  top: React.ReactNode;
  /** The code or the total. */
  stub: React.ReactNode;
  onClick?: () => void;
  semanticLabel?: string;
  className?: string;
}

/** ContrastTicket: two parts torn along a dashed line between round notches. */
export function Ticket({ top, stub, onClick, semanticLabel, className }: TicketProps) {
  const { wrap, seam, shape, ready } = useTicketPath("horizontal");
  return (
    <Pressable onClick={onClick} label={semanticLabel} className={cn("isolate", className)}>
      <div ref={wrap} className={cn("relative text-text-primary", !ready && "rounded-card border border-border-subtle bg-surface")}>
        {shape}
        <div className="relative p-xl">{top}</div>
        <div ref={seam} className="relative mx-[18px]">
          <div className={dashesH} />
        </div>
        <div className="relative p-xl">{stub}</div>
      </div>
    </Pressable>
  );
}

/** ContrastStubTicket: a wide pass with the code on a side stub (mirrors in RTL). */
export function StubTicket({ main, stub, stubWidth = 120, onClick, semanticLabel, className }: { main: React.ReactNode; stub: React.ReactNode; stubWidth?: number; onClick?: () => void; semanticLabel?: string; className?: string }) {
  const { wrap, seam, shape, ready } = useTicketPath("vertical");
  return (
    <Pressable onClick={onClick} label={semanticLabel} className={cn("isolate", className)}>
      <div ref={wrap} className={cn("relative flex text-text-primary", !ready && "rounded-card border border-border-subtle bg-surface")}>
        {shape}
        <div className="relative min-w-0 flex-1 p-xl">{main}</div>
        <div ref={seam} className="relative my-[18px] flex">
          <div className={dashesV} />
        </div>
        <div className="relative flex shrink-0 items-center justify-center p-lg" style={{ width: stubWidth }}>
          {stub}
        </div>
      </div>
    </Pressable>
  );
}

/* ── Parts ─────────────────────────────────────────────────────────────── */

/** ContrastTicketHeader: a status tag, the title and one quiet line. */
export function TicketHeader({ title, subtitle, status, statusVariant = "strong" }: { title: string; subtitle?: string; status?: string; statusVariant?: "neutral" | "outline" | "strong" }) {
  return (
    <div className="flex flex-col items-start gap-xs">
      {status && <Tag label={status} variant={statusVariant} className="mb-xs h-[28px] px-md text-label-medium" />}
      <h3 className="line-clamp-2 text-title-large font-bold">{title}</h3>
      {subtitle && <p className="text-body-small text-text-secondary">{subtitle}</p>}
    </div>
  );
}

/** ContrastTicketRoute: from and to, large, with an icon in the middle and dotted leaders. */
export function TicketRoute({ from, to, fromDetail, toDetail, middle, icon = "route", fromLabel = "From", toLabel = "To" }: { from: string; to: string; fromDetail?: string; toDetail?: string; middle?: string; icon?: ContrastIconName; fromLabel?: string; toLabel?: string }) {
  const say = useWords();
  const dots = "h-[2px] flex-1 bg-[radial-gradient(circle,var(--border-strong)_1px,transparent_1.5px)] bg-[length:6px_2px] bg-repeat-x";
  return (
    <div className="flex items-start gap-sm">
      <div className="flex min-w-0 flex-col">
        <span className="sr-only">{say(fromLabel)}: </span>
        <span className="truncate text-title-large font-bold">{from}</span>
        {fromDetail && <span className="text-body-small text-text-secondary">{fromDetail}</span>}
      </div>
      <div aria-hidden className="flex min-w-[64px] flex-1 items-center gap-xs self-center pt-xs">
        <span className={dots} />
        <span className="flex flex-col items-center">
          <Icon name={icon} size={24} />
          {middle && <span className="whitespace-nowrap text-label-medium text-text-secondary">{middle}</span>}
        </span>
        <span className={dots} />
      </div>
      <div className="flex min-w-0 flex-col">
        <span className="sr-only">{say(toLabel)}: </span>
        <span className="truncate text-title-large font-bold">{to}</span>
        {toDetail && <span className="text-body-small text-text-secondary">{toDetail}</span>}
      </div>
      {middle && <span className="sr-only">{middle}</span>}
    </div>
  );
}

/** ContrastTicketFacts: label-over-value pairs in equal columns. */
export function TicketFacts({ facts, columns = 3 }: { facts: [string, string][]; columns?: number }) {
  return (
    <dl className="grid gap-x-lg gap-y-md" style={{ gridTemplateColumns: `repeat(${columns}, minmax(0, 1fr))` }}>
      {facts.map(([k, v]) => (
        <div key={k} className="flex min-w-0 flex-col gap-xxs">
          <dt className="text-label-medium text-text-secondary">{k}</dt>
          <dd className="tabular truncate text-title-medium">{v}</dd>
        </div>
      ))}
    </dl>
  );
}

/** ContrastTicketLines: a receipt's lines and a bold total. */
export function TicketLines({ lines, totalLabel = "Total", total }: { lines: [string, string][]; totalLabel?: string; total?: string }) {
  const say = useWords();
  return (
    <dl className="flex flex-col gap-sm">
      {lines.map(([k, v]) => (
        <div key={k} className="flex justify-between gap-lg text-body-medium">
          <dt className="text-text-secondary">{k}</dt>
          <dd className="tabular">{v}</dd>
        </div>
      ))}
      {total && (
        <div className="mt-xs flex justify-between gap-lg border-t border-border-subtle pt-md text-title-medium font-bold">
          <dt>{say(totalLabel)}</dt>
          <dd className="tabular">{total}</dd>
        </div>
      )}
    </dl>
  );
}

/** ContrastTicketCode: the code mark, the reference large (always LTR) and a hint. */
export function TicketCode({ code, hint }: { code: string; hint?: string }) {
  return (
    <div className="flex items-center gap-xl">
      <CodeMark data={code} size={ticketMetrics.codeSize} />
      <div className="flex min-w-0 flex-col gap-xxs">
        <span dir="ltr" className="tabular text-headline-small font-semibold tracking-[0.5px]">
          {code}
        </span>
        {hint && <span className="text-body-medium text-text-secondary">{hint}</span>}
      </div>
    </div>
  );
}

/** ContrastTicketMeta: a small icon and one line. */
export function TicketMeta({ icon, text }: { icon: ContrastIconName; text: string }) {
  return (
    <span className="flex items-center gap-md text-body-medium text-text-secondary">
      <Icon name={icon} size={20} />
      <span className="truncate">{text}</span>
    </span>
  );
}

/** ContrastTicketCodeStack: the stub of a stub ticket — mark, reference, hint. */
export function TicketCodeStack({ code, hint, size = ticketMetrics.stubCodeSize }: { code: string; hint?: string; size?: number }) {
  return (
    <div className="flex flex-col items-center gap-sm text-center">
      <CodeMark data={code} size={size} />
      <span dir="ltr" className="tabular text-label-large tracking-[1px]">
        {code}
      </span>
      {hint && <span className="text-body-small text-text-secondary">{hint}</span>}
    </div>
  );
}

/* ── Ready-made ────────────────────────────────────────────────────────── */

export interface PassProps {
  title: string;
  details: [ContrastIconName, string][];
  code: string;
  status?: string;
  onClick?: () => void;
  semanticLabel?: string;
  className?: string;
}

/** ContrastPass: status, title, detail lines and the code on the side stub. */
export function Pass({ title, details, code, status, onClick, semanticLabel, className }: PassProps) {
  return (
    <StubTicket
      onClick={onClick}
      semanticLabel={semanticLabel}
      className={className}
      main={
        <div className="flex flex-col items-start gap-sm">
          {status && <Tag label={status} variant="strong" className="h-[28px] px-md text-label-medium" />}
          <h3 className="text-title-large font-bold">{title}</h3>
          <div className="flex flex-col gap-xs">
            {details.map(([i, t]) => (
              <TicketMeta key={t} icon={i} text={t} />
            ))}
          </div>
        </div>
      }
      stub={<TicketCodeStack code={code} />}
    />
  );
}

/** ContrastPass.today: the same pass on the day it is used — the time large. */
export function PassToday({ when, time, title, details, code, hint, onClick, className }: { when: string; time: string; title: string; details: [ContrastIconName, string][]; code: string; hint?: string; onClick?: () => void; className?: string }) {
  return (
    <StubTicket
      onClick={onClick}
      className={className}
      main={
        <div className="flex flex-col items-start gap-xs">
          <span className="text-label-large text-text-secondary">{when}</span>
          <span className="tabular text-headline-medium">{time}</span>
          <h3 className="text-title-small">{title}</h3>
          <div className="mt-xs flex flex-col gap-xs">
            {details.map(([i, t]) => (
              <TicketMeta key={t} icon={i} text={t} />
            ))}
          </div>
        </div>
      }
      stub={<TicketCodeStack code={code} hint={hint} />}
    />
  );
}

/** ContrastVoucher: the amount large, what it covers and when it ends; the code with Copy on the stub. */
export function Voucher({ amount, title, code, expiry, onCopy, copyLabel = "Copy", className }: { amount: string; title: string; code: string; expiry?: string; onCopy?: () => void; copyLabel?: string; className?: string }) {
  const say = useWords();
  const [copied, setCopied] = React.useState(false);
  return (
    <Ticket
      className={className}
      top={
        <div className="flex items-center gap-lg">
          <span className="tabular text-headline-medium">{amount}</span>
          <div className="flex min-w-0 flex-col gap-xxs">
            <span className="text-title-small font-bold">{title}</span>
            {expiry && <span className="text-body-small text-text-secondary">{expiry}</span>}
          </div>
        </div>
      }
      stub={
        <div className="flex items-center justify-between gap-md">
          <span dir="ltr" className="tabular text-title-large font-bold tracking-[1px]">
            {code}
          </span>
          <Button
            label={say(copied ? "Copied" : copyLabel)}
            icon={copied ? "check" : "copy"}
            variant="secondary"
            size="small"
            onClick={() => {
              try {
                void navigator.clipboard?.writeText(code).catch(() => {});
              } catch {
                /* clipboard unavailable */
              }
              setCopied(true);
              setTimeout(() => setCopied(false), 2000);
              onCopy?.();
            }}
          />
        </div>
      }
    />
  );
}

/* ── Code mark ─────────────────────────────────────────────────────────── */

const N = 25;
function codeCells(data: string): [number, number][] {
  const fixed = Array.from({ length: N }, () => new Array<boolean>(N).fill(false));
  const on: [number, number][] = [];
  const square = (x0: number, y0: number, s: number, f: (x: number, y: number) => boolean) => {
    for (let y = 0; y < s; y++)
      for (let x = 0; x < s; x++) {
        const gx = x0 + x;
        const gy = y0 + y;
        if (gx < 0 || gy < 0 || gx >= N || gy >= N) continue;
        fixed[gy][gx] = true;
        if (f(x, y)) on.push([gx, gy]);
      }
  };
  const finder = (x: number, y: number) => {
    const d = Math.max(Math.abs(x - 4), Math.abs(y - 4));
    return d === 3 || d <= 1;
  };
  square(-1, -1, 9, finder);
  square(N - 8, -1, 9, finder);
  square(-1, N - 8, 9, finder);
  square(N - 9, N - 9, 5, (x, y) => {
    const d = Math.max(Math.abs(x - 2), Math.abs(y - 2));
    return d === 2 || d === 0;
  });
  for (let i = 8; i < N - 8; i++) {
    fixed[6][i] = fixed[i][6] = true;
    if (i % 2 === 0) on.push([i, 6], [6, i]);
  }
  let h = 0x811c9dc5;
  for (let i = 0; i < data.length; i++) h = Math.imul(h ^ data.charCodeAt(i), 0x01000193) >>> 0;
  for (let y = 0; y < N; y++)
    for (let x = 0; x < N; x++) {
      if (fixed[y][x]) continue;
      h = (h ^ (h << 13)) >>> 0;
      h = (h ^ (h >>> 17)) >>> 0;
      h = (h ^ (h << 5)) >>> 0;
      if (h & 1) on.push([x, y]);
    }
  return on;
}

/** ContrastCodeMark: a QR-style placeholder drawn from `data` (same data, same mark). */
export function CodeMark({ data, size = 72, className }: { data: string; size?: number; className?: string }) {
  const say = useWords();
  const cells = React.useMemo(() => codeCells(data), [data]);
  return (
    <svg role="img" aria-label={say("Code {data}", { data })} width={size} height={size} viewBox={`0 0 ${N} ${N}`} shapeRendering="crispEdges" className={cn("shrink-0 text-text-primary", className)}>
      <path fill="currentColor" d={cells.map(([x, y]) => `M${x} ${y}h1.02v1.02h-1.02z`).join("")} />
    </svg>
  );
}
