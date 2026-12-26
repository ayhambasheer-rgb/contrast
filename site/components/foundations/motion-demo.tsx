"use client";

import * as React from "react";
import { Button, Icon } from "@/components/contrast";

/** Plays a token duration and curve on a pill that travels its track. */
export function MotionDemo({ name, ms, curve, label }: { name: string; ms: number; curve: string; label: string }) {
  const [on, setOn] = React.useState(false);
  const reduced = typeof window !== "undefined" && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  return (
    <div className="flex items-center gap-lg rounded-card border border-border-subtle bg-surface p-lg">
      <div className="w-[150px] shrink-0">
        <p className="font-mono text-label-medium">{name}</p>
        <p className="text-body-small text-text-secondary">{label}</p>
      </div>
      <div className="relative h-[32px] flex-1 rounded-control bg-surface-muted">
        <span
          aria-hidden
          className="absolute top-[4px] h-[24px] w-[48px] rounded-control bg-selected"
          style={{
            insetInlineStart: on ? "calc(100% - 52px)" : "4px",
            transitionProperty: "inset-inline-start",
            transitionDuration: reduced ? "0ms" : `${ms}ms`,
            transitionTimingFunction: curve,
          }}
        />
      </div>
      <Button label="Play" size="small" variant="secondary" icon="forward" onClick={() => setOn((o) => !o)} aria-label={`Play ${name}`} />
    </div>
  );
}

export function ReducedMotionNote() {
  const [r, setR] = React.useState(false);
  React.useEffect(() => {
    const m = window.matchMedia("(prefers-reduced-motion: reduce)");
    // eslint-disable-next-line react-hooks/set-state-in-effect -- reads a media query once
    setR(m.matches);
    const f = () => setR(m.matches);
    m.addEventListener("change", f);
    return () => m.removeEventListener("change", f);
  }, []);
  return (
    <p className="flex items-center gap-sm text-body-medium">
      <Icon name={r ? "check" : "info"} size={20} />
      {r ? "Reduce motion is on: every duration on this site is instant." : "Reduce motion is off on this device. Turn it on and every duration collapses to 0ms."}
    </p>
  );
}
