"use client";

import { cn } from "@/lib/utils";
import { useWords } from "./scope";

export interface SpinnerProps {
  /** Diameter: 24 by default (ContrastSize.iconMd). */
  size?: number;
  /** What screen readers announce. */
  semanticLabel?: string;
  className?: string;
  /** Decorative inside a control that announces loading itself. */
  decorative?: boolean;
}

/** ContrastSpinner: a circular spinner for short, unknown waits. */
export function Spinner({ size = 24, semanticLabel = "Loading", className, decorative }: SpinnerProps) {
  const say = useWords();
  const stroke = 2;
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return (
    <span
      role={decorative ? undefined : "status"}
      aria-label={decorative ? undefined : say(semanticLabel)}
      aria-hidden={decorative || undefined}
      className={cn("inline-flex shrink-0", className)}
      style={{ width: size, height: size }}
    >
      <svg
        width={size}
        height={size}
        viewBox={`0 0 ${size} ${size}`}
        className="animate-[contrast-spin_var(--motion-loop)_linear_infinite] motion-reduce:animate-none"
      >
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke="currentColor" strokeOpacity={0.2} strokeWidth={stroke} />
        <circle
          cx={size / 2}
          cy={size / 2}
          r={r}
          fill="none"
          stroke="currentColor"
          strokeWidth={stroke}
          strokeLinecap="round"
          strokeDasharray={`${c * 0.28} ${c}`}
        />
      </svg>
    </span>
  );
}
