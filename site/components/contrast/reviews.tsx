"use client";

import * as React from "react";
import { cn } from "@/lib/utils";
import { Icon } from "./icon";
import { Avatar } from "./labels";
import { Button } from "./buttons";
import { Card } from "./containers";
import { MeterRow } from "./data";
import { useWords } from "./scope";

const nf = (n: number, d = 0) => n.toLocaleString("en-US", { minimumFractionDigits: d, maximumFractionDigits: d });

/** ContrastStars: five read-only solid stars — ink up to the score (to the nearest half), grey after. */
export function Stars({ rating, size = 16, className }: { rating: number; size?: number; className?: string }) {
  const say = useWords();
  const halves = Math.round(Math.min(5, Math.max(0, rating)) * 2);
  return (
    <span role="img" aria-label={say("{n} out of 5 stars", { n: nf(rating, 1) })} className={cn("inline-flex gap-[2px]", className)}>
      {Array.from({ length: 5 }, (_, i) => (
        <span key={i} className="relative inline-flex">
          <Icon name="starFilled" size={size} className={halves >= (i + 1) * 2 ? "text-text-primary" : "text-border-strong"} />
          {halves === i * 2 + 1 && (
            // Half: the ink star clipped to its reading-start half.
            <span className="absolute inset-y-0 start-0 w-1/2 overflow-hidden">
              <Icon name="starFilled" size={size} className="max-w-[none] text-text-primary" />
            </span>
          )}
        </span>
      ))}
    </span>
  );
}

/** ContrastRating: the small meta — ★ 4.6 (1,204). */
export function Rating({ value, count, className }: { value: number; count?: number; className?: string }) {
  const say = useWords();
  return (
    <span className={cn("inline-flex items-center gap-xs text-body-medium", className)} role="img" aria-label={[say("{n} out of 5 stars", { n: nf(value, 1) }), count ? say("{n} reviews", { n: nf(count) }) : null].filter(Boolean).join(", ")}>
      <Icon name="starFilled" size={20} />
      <span aria-hidden className="tabular font-semibold">
        {nf(value, 1)}
      </span>
      {count !== undefined && (
        <span aria-hidden className="tabular text-body-small text-text-secondary">
          ({nf(count)})
        </span>
      )}
    </span>
  );
}

/** ContrastRatingSummary: the average large, its stars, the count and per-star bars. */
export function RatingSummary({ average, count, distribution, className }: { average: number; count: number; distribution?: number[]; className?: string }) {
  const say = useWords();
  return (
    <Card className={className}>
      <div className="flex items-center gap-xl">
        <div className="flex shrink-0 flex-col items-start">
          <p>
            <span className="tabular text-headline-medium">{nf(average, 1)}</span>
            <span className="text-label-large text-text-secondary"> / 5</span>
          </p>
          <Stars rating={average} size={18} />
          <span className="mt-xs text-body-small text-text-secondary">
            {count === 1 ? say("1 review") : say("{n} reviews", { n: nf(count) })}
          </span>
        </div>
        {distribution && (
          <div className="flex flex-1 flex-col">
            {distribution.slice(0, 5).map((d, i) => (
              <MeterRow key={i} label={String(5 - i)} semanticLabel={say(5 - i === 1 ? "1 star" : "{n} stars", { n: 5 - i })} value={d} showReading={false} labelWidth={16} />
            ))}
          </div>
        )}
      </div>
    </Card>
  );
}

/** ContrastReviewCard: avatar, name, stars and date, then two lines with "More" only when it overflows. */
export function ReviewCard({ name, date, rating, text, avatar, collapsedLines = 2, className }: { name: string; date: string; rating: number; text: string; avatar?: string; collapsedLines?: number; className?: string }) {
  const say = useWords();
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
        <Avatar name={name} image={avatar} size={32} />
        <div className="flex min-w-0 flex-col">
          <span className="text-title-medium font-bold">{name}</span>
          <span className="flex items-center gap-sm">
            <Stars rating={rating} size={16} />
            <span className="text-body-small text-text-secondary">{date}</span>
          </span>
        </div>
      </div>
      <p
        ref={ref}
        className="mt-sm text-body-medium"
        style={open ? undefined : { display: "-webkit-box", WebkitLineClamp: collapsedLines, WebkitBoxOrient: "vertical", overflow: "hidden" }}
      >
        {text}
      </p>
      {(overflows || open) && (
        <Button label={say(open ? "Less" : "More")} variant="tertiary" aria-expanded={open} onClick={() => setOpen((o) => !o)} className="-ms-md" />
      )}
    </Card>
  );
}

export const defaultRatingLabels = ["", "Poor", "Fair", "Good", "Very good", "Excellent"];

/** ContrastRatingInput: five 48px stars and a word for the score. */
export function RatingInput({ value, onValueChange, labels = defaultRatingLabels, prompt = "Tap to rate", className }: { value: number; onValueChange: (v: number) => void; labels?: string[]; prompt?: string; className?: string }) {
  const say = useWords();
  const refs = React.useRef<(HTMLButtonElement | null)[]>([]);
  return (
    <div className={cn("flex flex-col items-center gap-xs", className)}>
      <div role="radiogroup" aria-label={say("Rating")} className="flex">
        {[1, 2, 3, 4, 5].map((n) => (
          <button
            key={n}
            ref={(el) => {
              refs.current[n] = el;
            }}
            type="button"
            role="radio"
            aria-checked={value === n}
            aria-label={`${say(n === 1 ? "1 star" : "{n} stars", { n })}, ${say(labels[n])}`}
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
            <Icon name="starFilled" size={40} className={n <= value ? "text-text-primary" : "text-border-strong"} />
          </button>
        ))}
      </div>
      <span aria-live="polite" className={cn("text-label-large", !value && "font-regular text-text-secondary")}>
        {say(value ? labels[value] : prompt)}
      </span>
    </div>
  );
}
