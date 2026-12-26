"use client";

import * as React from "react";
import { Icon } from "@/components/contrast";
import { cn } from "@/lib/utils";

export function CopyButton({ value, label = "Copy code", className }: { value: string; label?: string; className?: string }) {
  const [copied, setCopied] = React.useState(false);
  return (
    <button
      type="button"
      aria-label={copied ? "Copied" : label}
      onClick={() => {
        navigator.clipboard?.writeText(value).then(
          () => {
            setCopied(true);
            setTimeout(() => setCopied(false), 1600);
          },
          () => {},
        );
      }}
      className={cn("state-layer inline-flex size-[36px] items-center justify-center rounded-full text-text-secondary hover:text-text-primary", className)}
    >
      <Icon name={copied ? "check" : "copy"} size={18} />
      <span aria-live="polite" className="sr-only">
        {copied ? "Copied" : ""}
      </span>
    </button>
  );
}
