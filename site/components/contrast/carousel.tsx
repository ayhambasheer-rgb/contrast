"use client";

import * as React from "react";
import { cn } from "@/lib/utils";

/** ContrastPageDots: the current page an elongated pill, the rest small dots. */
export function PageDots({ count, index, onSelect, semanticLabel = "Slide", className }: { count: number; index: number; onSelect?: (i: number) => void; semanticLabel?: string; className?: string }) {
  return (
    <div
      role={onSelect ? "slider" : "img"}
      tabIndex={onSelect ? 0 : undefined}
      aria-label={onSelect ? semanticLabel : `${semanticLabel} ${index + 1} of ${count}`}
      aria-valuemin={onSelect ? 1 : undefined}
      aria-valuemax={onSelect ? count : undefined}
      aria-valuenow={onSelect ? index + 1 : undefined}
      aria-valuetext={onSelect ? `${semanticLabel} ${index + 1} of ${count}` : undefined}
      onKeyDown={(e) => {
        if (!onSelect) return;
        const rtl = getComputedStyle(e.currentTarget).direction === "rtl";
        const next = e.key === (rtl ? "ArrowLeft" : "ArrowRight") || e.key === "ArrowUp";
        const prev = e.key === (rtl ? "ArrowRight" : "ArrowLeft") || e.key === "ArrowDown";
        if (next) onSelect((index + 1) % count);
        if (prev) onSelect((index - 1 + count) % count);
      }}
      className={cn("inline-flex items-center rounded-control", className)}
    >
      {Array.from({ length: count }, (_, i) => (
        <span
          key={i}
          aria-hidden
          onClick={onSelect ? () => onSelect(i) : undefined}
          className={cn("flex h-[48px] items-center justify-center", onSelect ? "w-[24px] cursor-pointer" : "w-[16px]", i === index && (onSelect ? "w-[36px]" : "w-[32px]"))}
        >
          <span
            className={cn(
              "h-[8px] rounded-full transition-[width,background-color] duration-normal ease-standard",
              i === index ? "w-[24px] bg-selected" : "w-[8px] bg-border-strong",
            )}
          />
        </span>
      ))}
    </div>
  );
}

export interface CarouselProps {
  count: number;
  renderItem: (i: number) => React.ReactNode;
  /** Media height (208 by default). */
  height?: number;
  /** Autoplay interval in ms (5000). */
  interval?: number;
  /** How long a touch pauses autoplay, in ms (8000). */
  pauseAfterTouch?: number;
  autoplay?: boolean;
  semanticLabel?: string;
  onPageChange?: (i: number) => void;
  className?: string;
}

/**
 * ContrastCarousel: one rounded slide at a time; loops, autoplays every 5s,
 * pauses 8s after a touch, never moves under reduce motion.
 */
export function Carousel({ count, renderItem, height = 208, interval = 5000, pauseAfterTouch = 8000, autoplay = true, semanticLabel = "Slide", onPageChange, className }: CarouselProps) {
  const [index, setIndex] = React.useState(0);
  const pausedUntil = React.useRef(0);
  const drag = React.useRef<{ x: number; dx: number } | null>(null);
  const [dx, setDx] = React.useState(0);
  const go = React.useCallback(
    (i: number, touched = false) => {
      const n = ((i % count) + count) % count;
      setIndex(n);
      onPageChange?.(n);
      if (touched) pausedUntil.current = Date.now() + pauseAfterTouch;
    },
    [count, onPageChange, pauseAfterTouch],
  );
  React.useEffect(() => {
    if (!autoplay || count < 2) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const t = setInterval(() => {
      if (Date.now() < pausedUntil.current || document.hidden) return;
      setIndex((i) => {
        const n = (i + 1) % count;
        onPageChange?.(n);
        return n;
      });
    }, interval);
    return () => clearInterval(t);
  }, [autoplay, count, interval, onPageChange]);

  return (
    <div className={cn("flex flex-col items-center gap-xs", className)} aria-roledescription="carousel" role="region" aria-label={semanticLabel}>
      <div
        className="relative w-full touch-pan-y overflow-hidden rounded-media"
        style={{ height }}
        onPointerDown={(e) => {
          drag.current = { x: e.clientX, dx: 0 };
          pausedUntil.current = Date.now() + pauseAfterTouch;
          (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
        }}
        onPointerMove={(e) => {
          if (!drag.current) return;
          drag.current.dx = e.clientX - drag.current.x;
          setDx(drag.current.dx);
        }}
        onPointerUp={(e) => {
          const d = drag.current?.dx ?? 0;
          drag.current = null;
          setDx(0);
          const rtl = getComputedStyle(e.currentTarget).direction === "rtl";
          if (Math.abs(d) > 40) go(index + ((d < 0) !== rtl ? 1 : -1), true);
        }}
        onPointerCancel={() => {
          drag.current = null;
          setDx(0);
        }}
      >
        <div
          className={cn("flex h-full", dx === 0 && "transition-transform duration-slow ease-standard")}
          style={{ transform: `translateX(calc(${index * -100}% * var(--dir-sign, 1) + ${dx}px))` }}
        >
          {Array.from({ length: count }, (_, i) => (
            <div
              key={i}
              role="group"
              aria-roledescription="slide"
              aria-label={`${semanticLabel} ${i + 1} of ${count}`}
              aria-hidden={i !== index}
              className="h-full w-full shrink-0"
            >
              {renderItem(i)}
            </div>
          ))}
        </div>
      </div>
      <PageDots count={count} index={index} onSelect={(i) => go(i, true)} semanticLabel={semanticLabel} />
    </div>
  );
}
