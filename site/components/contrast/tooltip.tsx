"use client";

import * as React from "react";
import { Tooltip as T } from "radix-ui";
import { cn } from "@/lib/utils";
import { slotted, useScopeAttrs } from "./scope";

export interface TooltipProps {
  /** A short label: what the control does. */
  message: string;
  /** The control it names (must be focusable). */
  children: React.ReactElement;
  side?: "top" | "bottom" | "left" | "right";
  /** Start open (documentation previews). */
  defaultOpen?: boolean;
}

/**
 * ContrastTooltip: a short inverse label with 4px corners. It waits 800ms, so
 * a resting pointer does not pop it over the content.
 */
export function Tooltip({ message, children, side = "top", defaultOpen }: TooltipProps) {
  const scope = useScopeAttrs();
  return (
    <T.Provider delayDuration={800} skipDelayDuration={200}>
      <T.Root defaultOpen={defaultOpen}>
        <T.Trigger {...slotted}>{children}</T.Trigger>
        <T.Portal>
          <T.Content
            side={side}
            sideOffset={6}
            dir={scope.dir}
            className={cn(
              scope.className,
              "z-50 max-w-[240px] rounded-tooltip bg-surface-inverse px-sm py-xs text-body-small text-on-surface-inverse",
              "data-[state=delayed-open]:animate-in data-[state=delayed-open]:fade-in-0 data-[state=closed]:animate-out data-[state=closed]:fade-out-0",
            )}
          >
            {message}
          </T.Content>
        </T.Portal>
      </T.Root>
    </T.Provider>
  );
}
