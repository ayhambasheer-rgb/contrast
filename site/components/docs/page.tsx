import Link from "next/link";
import * as React from "react";
import { Icon } from "@/components/contrast";
import { neighbours } from "@/lib/docs/nav";
import { cn } from "@/lib/utils";

export function PageHeader({ eyebrow, title, description, children }: { eyebrow?: string; title: string; description?: React.ReactNode; children?: React.ReactNode }) {
  return (
    <header className="flex flex-col gap-md pb-xl">
      {eyebrow && <p className="text-label-medium text-text-secondary">{eyebrow}</p>}
      <h1 className="text-headline-large sm:text-display-small">{title}</h1>
      {description && <p className="max-w-[720px] text-body-large text-text-secondary">{description}</p>}
      {children}
    </header>
  );
}

export function H2({ id, children, className }: { id: string; children: React.ReactNode; className?: string }) {
  return (
    <h2 id={id} data-toc className={cn("scroll-mt-24 border-b border-border-subtle pt-xxl pb-sm text-headline-small", className)}>
      <a href={`#${id}`} className="hover:underline hover:underline-offset-4">
        {children}
      </a>
    </h2>
  );
}

export function H3({ id, children }: { id: string; children: React.ReactNode }) {
  return (
    <h3 id={id} data-toc className="scroll-mt-24 pt-xl pb-xs text-title-large">
      {children}
    </h3>
  );
}

export function P({ children, className }: { children: React.ReactNode; className?: string }) {
  return <p className={cn("max-w-[760px] text-body-large leading-body", className)}>{children}</p>;
}

/** Inline code. */
export function C({ children }: { children: React.ReactNode }) {
  return <code className="rounded-sm bg-surface-muted px-[6px] py-[1px] font-mono text-[0.875em]">{children}</code>;
}

/** Renders `backticks` in plain doc text as inline code. */
export function DocText({ text }: { text: string }) {
  const parts = text.split(/(`[^`]+`)/g);
  return (
    <>
      {parts.map((p, i) =>
        p.startsWith("`") ? (
          <C key={i}>{p.slice(1, -1)}</C>
        ) : (
          <React.Fragment key={i}>{p.replace(/\*\*([^*]+)\*\*/g, "$1")}</React.Fragment>
        ),
      )}
    </>
  );
}

export function Callout({ icon = "info", title, children }: { icon?: "info" | "warning" | "success" | "book"; title?: string; children: React.ReactNode }) {
  return (
    <div className="flex gap-md rounded-container border border-border-strong bg-surface p-lg">
      <Icon name={icon} className="mt-xxs" />
      <div className="flex flex-col gap-xs text-body-medium">
        {title && <p className="text-title-small">{title}</p>}
        <div className="text-text-primary">{children}</div>
      </div>
    </div>
  );
}

export function Pager({ href }: { href: string }) {
  const { prev, next } = neighbours(href);
  return (
    <nav aria-label="Pages" className="mt-huge flex items-center justify-between gap-md border-t border-border-subtle pt-xl">
      {prev ? (
        <Link href={prev.href} className="state-layer flex min-h-[48px] items-center gap-sm rounded-control border border-border-subtle bg-surface ps-md pe-lg text-label-large">
          <Icon name="back" size={20} />
          {prev.title}
        </Link>
      ) : (
        <span />
      )}
      {next && (
        <Link href={next.href} className="state-layer flex min-h-[48px] items-center gap-sm rounded-control border border-border-subtle bg-surface ps-lg pe-md text-label-large">
          {next.title}
          <Icon name="forward" size={20} />
        </Link>
      )}
    </nav>
  );
}
