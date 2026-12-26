"use client";

import * as React from "react";
import { ContrastScope, Icon, ToastProvider } from "@/components/contrast";
import { cn } from "@/lib/utils";

const tabs = ["Preview", "Flutter"] as const;

/**
 * The shadcn-style preview card: a live, interactive preview with local
 * theme and direction switches, and the Flutter snippet in the second tab.
 */
export function ComponentPreview({
  title,
  description,
  id,
  layout = "center",
  children,
  code,
}: {
  title?: string;
  description?: string;
  id?: string;
  layout?: "center" | "stretch" | "narrow";
  children: React.ReactNode;
  /** The rendered code block (server-highlighted). */
  code: React.ReactNode;
}) {
  const [tab, setTab] = React.useState<(typeof tabs)[number]>("Preview");
  const [theme, setTheme] = React.useState<"light" | "dark" | undefined>(undefined);
  const [dir, setDir] = React.useState<"ltr" | "rtl" | undefined>(undefined);
  const uid = React.useId();
  return (
    <section aria-labelledby={title ? `${uid}-t` : undefined} className="flex flex-col gap-md">
      {title && (
        <div className="flex flex-col gap-xxs">
          <h3 id={id} data-toc className="scroll-mt-24 text-title-medium">
            <span id={`${uid}-t`}>{title}</span>
          </h3>
          {description && <p className="text-body-medium text-text-secondary">{description}</p>}
        </div>
      )}
      <div className="flex items-center justify-between gap-md">
        <div role="tablist" aria-label={`${title ?? "Example"} view`} className="inline-flex rounded-control border border-border-subtle bg-surface p-[3px]">
          {tabs.map((t) => (
            <button
              key={t}
              role="tab"
              type="button"
              id={`${uid}-${t}`}
              aria-selected={tab === t}
              aria-controls={`${uid}-panel`}
              onClick={() => setTab(t)}
              className={cn(
                "h-[34px] rounded-control px-md text-label-medium transition-colors duration-normal",
                tab === t ? "bg-selected font-bold text-on-selected" : "state-layer text-text-primary",
              )}
            >
              {t}
            </button>
          ))}
        </div>
        {tab === "Preview" && (
          <div className="flex items-center gap-xxs">
            <button
              type="button"
              aria-pressed={theme === "dark"}
              aria-label="Preview in dark theme"
              title="Preview in dark theme"
              onClick={() => setTheme((t) => (t === "dark" ? "light" : t === "light" ? undefined : "dark"))}
              className={cn("state-layer inline-flex h-[36px] items-center gap-xs rounded-control px-sm text-label-small", theme ? "text-text-primary" : "text-text-secondary")}
            >
              <Icon name={theme === "dark" ? "darkMode" : theme === "light" ? "lightMode" : "darkMode"} size={18} />
              <span className="hidden sm:inline">{theme ? (theme === "dark" ? "Dark" : "Light") : "Theme"}</span>
            </button>
            <button
              type="button"
              aria-pressed={dir === "rtl"}
              aria-label="Preview right-to-left"
              title="Preview right-to-left"
              onClick={() => setDir((d) => (d === "rtl" ? "ltr" : d === "ltr" ? undefined : "rtl"))}
              className={cn("state-layer inline-flex h-[36px] items-center gap-xs rounded-control px-sm text-label-small", dir ? "text-text-primary" : "text-text-secondary")}
            >
              <Icon name="textDirection" size={18} />
              <span className="hidden sm:inline">{dir ? dir.toUpperCase() : "Dir"}</span>
            </button>
          </div>
        )}
      </div>
      <div id={`${uid}-panel`} role="tabpanel" aria-labelledby={`${uid}-${tab}`}>
        {tab === "Preview" ? (
          <ContrastScope
            theme={theme}
            dir={dir}
            className="relative overflow-hidden rounded-card border border-border-subtle bg-canvas text-text-primary"
          >
            <ToastProvider>
              <div
                className={cn(
                  "flex min-h-[240px] w-full items-center justify-center p-lg sm:p-xxl",
                  layout === "narrow" && "[&>*]:max-w-[420px]",
                  layout !== "center" && "[&>*]:w-full",
                )}
              >
                {children}
              </div>
            </ToastProvider>
          </ContrastScope>
        ) : (
          code
        )}
      </div>
    </section>
  );
}
