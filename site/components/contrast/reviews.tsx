"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon } from "./icon";
import { Avatar } from "./labels";
import { Card } from "./containers";

const nf = (n: number, d = 0) => n.toLocaleString("en-US", { minimumFractionDigits: d, maximumFractionDigits: d });

/** ContrastStars: five read-only solid stars — ink up to the score (rounded down), grey after. */
export function Stars({ rating, size = 16, className }: { rating: number; size?: number; className?: string }) {
  const whole = Math.floor(rating);
  return (
    <span role="img" aria-label={`${nf(rating, 1)} out of 5 stars`} className={cn("inline-flex gap-[2px]", className)}>
      {Array.from({ length: 5 }, (_, i) => (
        <Icon key={i} name="starFilled" size={size} className={i < whole ? "text-text-primary" : "text-border-strong"} />
      ))}
    </span>
  );
}

/** ContrastRating: the small meta — ★ 4.6 (1,204). */
export function Rating({ value, count, className }: { value: number; count?: number; className?: string }) {
  return (
    <span className={cn("inline-flex items-center gap-xs text-label-medium", className)} aria-label={`Rated ${nf(value, 1)} out of 5${count ? `, ${nf(count)} reviews` : ""}`}>
      <Icon name="starFilled" size={16} />
      <span aria-hidden className="tabular">
        {nf(value, 1)}
      </span>
      {count !== undefined && (
        <span aria-hidden className="tabular font-regular text-text-secondary">
          ({nf(count)})
        </span>
      )}
    </span>
  );
}

/** ContrastRatingSummary: the average large, its stars, the count and per-star bars. */
export function RatingSummary({ average, count, distribution, className }: { average: number; count: number; distribution?: number[]; className?: string }) {
  return (
    <Card className={className}>
      <div className="flex items-center gap-xl">
        <div className="flex flex-[2] flex-col items-start">
          <p>
            <span className="tabular text-headline-medium">{nf(average, 1)}</span>
            <span className="text-label-large text-text-secondary"> / 5</span>
          </p>
          <Stars rating={average} size={20} />
          <span className="mt-xs text-body-small text-text-secondary">
            {nf(count)} {count === 1 ? "review" : "reviews"}
          </span>
        </div>
        {distribution && (
          <ul className="flex flex-[3] flex-col">
            {distribution.slice(0, 5).map((d, i) => (
              <li key={i} className="flex items-center gap-xs py-xxs" aria-label={`${5 - i} stars, ${Math.round(d * 100)}%`}>
                <span aria-hidden className="tabular w-[16px] text-label-medium text-text-secondary">
                  {5 - i}
                </span>
                <span aria-hidden className="relative h-[4px] flex-1 overflow-hidden rounded-full bg-surface-muted">
                  <span className="absolute inset-y-0 start-0 rounded-full bg-text-primary" style={{ width: `${Math.max(2, d * 100)}%` }} />
                </span>
              </li>
            ))}
          </ul>
        )}
      </div>
    </Card>
  );
}

/** ContrastReviewCard: avatar, name, stars and date, then two lines with "More" only when it overflows. */
export function ReviewCard({ name, date, rating, text, avatar, collapsedLines = 2, className }: { name: string; date: string; rating: number; text: string; avatar?: string; collapsedLines?: number; className?: string }) {
  const [open, setOpen] = React.useState(false);
  const [overflows, setOverflows] = React.useState(false);
  const ref = React.useRef<HTMLParagraphElement>(null);
  React.useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const check = () => setOverflows(el.scrollHeight > el.clientHeight + 1);
    check();
    const ro = new ResizeObserver(check);
    ro.observe(el);
    return () => ro.disconnect();
  }, [text]);
  return (
    <Card className={className}>
      <div className="flex items-center gap-md">
        <Avatar name={name} image={avatar} size={40} />
        <div className="flex min-w-0 flex-col">
          <span className="text-title-small">{name}</span>
          <span className="flex items-center gap-sm">
            <Stars rating={rating} size={14} />
            <span className="text-body-small text-text-secondary">{date}</span>
          </span>
        </div>
      </div>
      <p
        ref={ref}
        className="mt-md text-body-medium"
        style={open ? undefined : { display: "-webkit-box", WebkitLineClamp: collapsedLines, WebkitBoxOrient: "vertical", overflow: "hidden" }}
      >
        {text}
      </p>
      {(overflows || open) && (
        <button type="button" onClick={() => setOpen((o) => !o)} aria-expanded={open} className="state-layer -ms-sm mt-xs min-h-[40px] rounded-control px-sm text-label-large underline underline-offset-[3px]">
          {open ? "Less" : "More"}
        </button>
      )}
    </Card>
  );
}

export const defaultRatingLabels = ["", "Poor", "Fair", "Good", "Very good", "Excellent"];

/** ContrastRatingInput: five 48px stars and a word for the score. */
export function RatingInput({ value, onValueChange, labels = defaultRatingLabels, prompt = "Tap to rate", className }: { value: number; onValueChange: (v: number) => void; labels?: string[]; prompt?: string; className?: string }) {
  const refs = React.useRef<(HTMLButtonElement | null)[]>([]);
  return (
    <div className={cn("flex flex-col items-center gap-xs", className)}>
      <div role="radiogroup" aria-label="Rating" className="flex">
        {[1, 2, 3, 4, 5].map((n) => (
          <button
            key={n}
            ref={(el) => {
              refs.current[n] = el;
            }}
            type="button"
            role="radio"
            aria-checked={value === n}
            aria-label={`${n} ${n === 1 ? "star" : "stars"}, ${labels[n]}`}
            tabIndex={value === n || (value === 0 && n === 1) ? 0 : -1}
            onClick={() => onValueChange(n)}
            onKeyDown={(e) => {
              const rtl = getComputedStyle(e.currentTarget).direction === "rtl";
              const inc = e.key === "ArrowUp" || e.key === (rtl ? "ArrowLeft" : "ArrowRight");
              const dec = e.key === "ArrowDown" || e.key === (rtl ? "ArrowRight" : "ArrowLeft");
              if (inc || dec) {
                e.preventDefault();
                const v = Math.min(5, Math.max(1, (value || 0) + (inc ? 1 : -1)));
                onValueChange(v);
                refs.current[v]?.focus();
              }
            }}
            className="state-layer inline-flex size-[48px] items-center justify-center rounded-full"
          >
            <Icon name="starFilled" size={32} className={n <= value ? "text-text-primary" : "text-border-strong"} />
          </button>
        ))}
      </div>
      <span aria-live="polite" className={cn("text-label-large", !value && "font-regular text-text-secondary")}>
        {value ? labels[value] : prompt}
      </span>
    </div>
  );
}
