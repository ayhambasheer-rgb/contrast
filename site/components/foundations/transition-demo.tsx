"use client";

import * as React from "react";
import { BottomNav, Button, Card, Divider, IconBubble, ListTile, SummaryRow, StepIndicator, TopBar } from "@/components/contrast";

// The three page transitions of package:contrast, redrawn for the web with the
// Web Animations API so the Motion page can show them next to the tokens.

const ms = (token: string) => (typeof window === "undefined" ? 0 : parseFloat(getComputedStyle(document.documentElement).getPropertyValue(token)) || 0);
const ease = (token: string) => getComputedStyle(document.documentElement).getPropertyValue(token).trim() || "ease";
const rows = ["Order #1042", "Order #1041", "Order #1039"];

/** ContrastOpenCard: the page is revealed from the card's own rectangle. */
function OpenDemo() {
  const frame = React.useRef<HTMLDivElement>(null);
  const page = React.useRef<HTMLDivElement>(null);
  const [from, setFrom] = React.useState<number | null>(null);
  const cards = React.useRef<(HTMLDivElement | null)[]>([]);

  const run = (i: number, closing: boolean) => {
    const f = frame.current!.getBoundingClientRect();
    const c = cards.current[i]!.getBoundingClientRect();
    const shut = `inset(${c.top - f.top}px ${f.right - c.right}px ${f.bottom - c.bottom}px ${c.left - f.left}px round 20px)`;
    const open = "inset(0px 0px 0px 0px round 0px)";
    return page.current!.animate(
      [
        { clipPath: shut, opacity: 0 },
        { opacity: 1, offset: 0.4 },
        { clipPath: open, opacity: 1 },
      ],
      { duration: ms("--motion-slow"), easing: ease("--ease-standard"), direction: closing ? "reverse" : "normal", fill: "both" },
    );
  };
  React.useLayoutEffect(() => {
    if (from !== null) run(from, false);
  }, [from]);

  return (
    <div ref={frame} className="relative h-full overflow-hidden">
      <div inert={from !== null} className="flex h-full flex-col gap-sm px-lg pt-lg">
        {rows.map((r, i) => (
          <div key={r} ref={(el) => void (cards.current[i] = el)}>
            <Card padding="md" onClick={() => setFrom(i)}>
              <span className="flex items-center gap-md">
                <IconBubble icon="ticket" />
                <span className="text-title-small">{r}</span>
              </span>
            </Card>
          </div>
        ))}
      </div>
      {from !== null && (
        <div ref={page} className="absolute inset-0 bg-canvas">
          <TopBar title={rows[from]} onBack={() => void run(from, true).finished.then(() => setFrom(null))} />
          <div className="px-lg">
            <Card>
              <SummaryRow label="Items" value="3" />
              <SummaryRow label="Arrives" value="Jan 8" />
              <Divider className="my-sm" />
              <SummaryRow label="Total" value="120.00" emphasized />
            </Card>
          </div>
        </div>
      )}
    </div>
  );
}

const steps = ["Delivery", "Payment", "Review"];
const stepText = ["Choose where and when it arrives.", "Choose how to pay.", "Look it over, then place the order."];

/** ContrastStepSwitcher: the old step leaves as the new one comes in beside it. */
function StepDemo() {
  const box = React.useRef<HTMLDivElement>(null);
  const [step, setStep] = React.useState(0);
  const go = async (next: number) => {
    const el = box.current!;
    const way = (next > step ? 1 : -1) * (getComputedStyle(el).direction === "rtl" ? -1 : 1);
    const half = ms("--motion-normal") / 2;
    await el.animate([{ opacity: 1 }, { opacity: 0, transform: `translateX(${-15 * way}px)` }], { duration: half, easing: ease("--ease-exit") }).finished;
    setStep(next);
    el.animate([{ opacity: 0, transform: `translateX(${15 * way}px)` }, { opacity: 1, transform: "none" }], { duration: half, easing: ease("--ease-enter") });
  };
  return (
    <div className="flex h-full flex-col gap-lg p-lg">
      <StepIndicator steps={steps} current={step} />
      <div ref={box} className="flex-1" aria-live="polite">
        <Card>
          <p className="text-title-small">{steps[step]}</p>
          <p className="mt-xs text-body-medium text-text-secondary">{stepText[step]}</p>
        </Card>
      </div>
      <div className="flex justify-between">
        <Button label="Back" size="medium" variant="secondary" disabled={step === 0} onClick={() => void go(step - 1)} />
        <Button label="Next" size="medium" disabled={step === steps.length - 1} onClick={() => void go(step + 1)} />
      </div>
    </div>
  );
}

const tabs = [
  { icon: "home", label: "Home" },
  { icon: "ticket", label: "Orders" },
  { icon: "person", label: "Account" },
] as const;

/** ContrastTabSwitcher: every page stays mounted, so its scroll stays too. */
function TabDemo() {
  const pages = React.useRef<(HTMLDivElement | null)[]>([]);
  const [tab, setTab] = React.useState(0);
  const go = (next: number) => {
    if (next === tab) return;
    setTab(next);
    const all = ms("--motion-normal");
    pages.current[tab]!.animate([{ opacity: 1, visibility: "visible" }, { opacity: 0, visibility: "visible" }], { duration: all * 0.3, easing: ease("--ease-exit") });
    pages.current[next]!.animate([{ opacity: 0, transform: "scale(0.96)" }, { opacity: 1, transform: "none" }], { duration: all * 0.7, delay: all * 0.3, easing: ease("--ease-enter"), fill: "backwards" });
  };
  return (
    <div className="relative h-full overflow-hidden">
      {tabs.map((t, i) => (
        <div key={t.label} ref={(el) => void (pages.current[i] = el)} inert={i !== tab} className={`scrollbar-none absolute inset-0 overflow-y-auto px-lg pt-lg pb-[104px] ${i === tab ? "" : "invisible"}`}>
          <p className="text-title-large">{t.label}</p>
          <div className="on-surface mt-md overflow-hidden rounded-card border border-border-subtle bg-surface">
            {Array.from({ length: 8 }, (_, k) => (
              <React.Fragment key={k}>
                {k > 0 && <Divider indent={16} />}
                <ListTile title={`${t.label} ${k + 1}`} />
              </React.Fragment>
            ))}
          </div>
        </div>
      ))}
      <BottomNav className="absolute inset-x-0 bottom-0" destinations={[...tabs]} value={tab} onValueChange={go} />
    </div>
  );
}

const demos = { open: OpenDemo, step: StepDemo, tab: TabDemo };

/** One transition, live, in a small frame. */
export function TransitionDemo({ title, text, kind }: { title: string; text: string; kind: keyof typeof demos }) {
  const Demo = demos[kind];
  return (
    <figure className="flex flex-col gap-md">
      <div className="h-[360px] overflow-hidden rounded-card border border-border-subtle bg-canvas">
        <Demo />
      </div>
      <figcaption>
        <p className="text-title-small">{title}</p>
        <p className="mt-xxs text-body-medium text-text-secondary">{text}</p>
      </figcaption>
    </figure>
  );
}
