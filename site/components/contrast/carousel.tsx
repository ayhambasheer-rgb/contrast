"use client";

import * as React from "react";
import { cn } from "@/lib/utils";

/** ContrastPageDots: the current page an elongated pill, the rest small dots. */
export function PageDots({ count, index, onSelect, semanticLabel = "Slide", onPhoto, className }: { count: number; index: number; onSelect?: (i: number) => void; semanticLabel?: string; onPhoto?: boolean; className?: string }) {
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
          className={cn("flex h-[24px] min-w-[16px] items-center justify-center", onSelect ? "min-w-[24px] cursor-pointer px-xs" : "px-xxs")}
        >
          <span
            className={cn(
              "h-[6px] rounded-full transition-[width,background-color] duration-normal ease-standard",
              i === index ? "w-[32px]" : "w-[12px]",
              onPhoto ? (i === index ? "bg-white" : "bg-white/40") : i === index ? "bg-selected" : "bg-border-strong",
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
  semanticLabel?: string;
  onPageChange?: (i: number) => void;
  className?: string;
}

/**
 * ContrastCarousel: one rounded slide at a time. Swipe or tap a dot; it loops
 * both ways and never moves on its own.
 */
export function Carousel({ count, renderItem, height = 208, semanticLabel = "Slide", onPageChange, className }: CarouselProps) {
  const [index, setIndex] = React.useState(0);
  const drag = React.useRef<{ x: number; dx: number } | null>(null);
  const [dx, setDx] = React.useState(0);
  const go = React.useCallback(
    (i: number) => {
      const n = ((i % count) + count) % count;
      setIndex(n);
      onPageChange?.(n);
    },
    [count, onPageChange],
  );
  return (
    <div className={cn("flex flex-col items-center", className)} aria-roledescription="carousel" role="region" aria-label={semanticLabel}>
      <div
        className="relative w-full touch-pan-y overflow-hidden rounded-media"
        style={{ height }}
        onPointerDown={(e) => {
          drag.current = { x: e.clientX, dx: 0 };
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
          if (Math.abs(d) > 40) go(index + ((d < 0) !== rtl ? 1 : -1));
        }}
        onPointerCancel={() => {
          drag.current = null;
          setDx(0);
        }}
      >
        <div
          className={cn("flex h-full", dx === 0 && "transition-transform duration-normal ease-standard")}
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
      <PageDots count={count} index={index} onSelect={go} semanticLabel={semanticLabel} />
    </div>
  );
}
