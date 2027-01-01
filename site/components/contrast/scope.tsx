"use client";

import * as React from "react";
import { Direction } from "radix-ui";

export interface ContrastScopeValue {
  theme?: "light" | "dark";
  dir?: "ltr" | "rtl";
  /** Where dialogs, sheets and toasts portal to (a phone frame). */
  container?: HTMLElement | null;
  /** The components' own words in another language, by their English. */
  words?: ContrastWords;
}

/** English to another language, for example `arabicWords`. Missing words stay English. */
export type ContrastWords = Record<string, string>;

/**
 * Radix's `asChild`, spread instead of written out. In a project set up for
 * Base UI, `shadcn add` rewrites a literal `asChild`, which breaks these
 * Radix triggers.
 */
export const slotted = { asChild: true } as const;

const ScopeContext = React.createContext<ContrastScopeValue>({});

export function useContrastScope() {
  return React.useContext(ScopeContext);
}

/**
 * ContrastScope: a themed, directional region (like ContrastTheme in
 * Flutter). Overlays opened inside it keep its theme and direction.
 */
export function ContrastScope({
  theme,
  dir,
  container,
  words,
  className,
  children,
  as: As = "div",
  ...rest
}: ContrastScopeValue & React.HTMLAttributes<HTMLElement> & { as?: React.ElementType }) {
  const parent = useContrastScope();
  const value = React.useMemo(
    () => ({ theme: theme ?? parent.theme, dir: dir ?? parent.dir, container: container ?? parent.container, words: words ?? parent.words }),
    [theme, dir, container, words, parent.theme, parent.dir, parent.container, parent.words],
  );
  const inner = (
    <ScopeContext.Provider value={value}>
      <As className={[theme, className].filter(Boolean).join(" ") || undefined} dir={dir} {...rest}>
        {children}
      </As>
    </ScopeContext.Provider>
  );
  return value.dir ? <Direction.Provider dir={value.dir}>{inner}</Direction.Provider> : inner;
}

/** Props for portalled content so it keeps the scope's theme and direction. */
export function useScopeAttrs() {
  const s = useContrastScope();
  return { className: s.theme, dir: s.dir };
}

/**
 * Says one of the components' own words in the scope's language. Most are only
 * heard, by screen readers. Every word here needs an entry in arabic.ts.
 */
export function useWords() {
  const { words } = useContrastScope();
  return (english: string, values?: Record<string, string | number>) =>
    (words?.[english] ?? english).replace(/\{(\w+)\}/g, (all, key) => String(values?.[key] ?? all));
}
