import Link from "next/link";
import { SiteHeader } from "@/components/docs/site-header";
import { SiteFooter } from "@/components/docs/site-footer";
import { Showcase } from "@/components/docs/showcase";
import { CodeBlock } from "@/components/docs/code-block";
import { Icon } from "@/components/contrast/icon";
import { components } from "@/lib/docs/components";
import { patterns } from "@/lib/docs/patterns";
import { VERSION } from "@/lib/site";

export default function Home() {
  return (
    <>
      <SiteHeader />
      <main id="main">
        <section className="mx-auto flex max-w-[1200px] flex-col items-center px-lg pt-huge pb-xxxl text-center">
          <Link href="/docs/getting-started" className="state-layer inline-flex h-[32px] items-center gap-sm rounded-control border border-border-subtle bg-surface ps-xs pe-md text-label-medium">
            <span className="rounded-control bg-selected px-sm py-[2px] text-label-small text-on-selected">v{VERSION}</span>
            Now with a Claude Code plugin
            <Icon name="forward" size={16} />
          </Link>
          <h1 className="mt-xl max-w-[880px] text-[40px] font-bold leading-[1.15] tracking-[-0.5px] sm:text-[60px] sm:tracking-[-1px]">
            A monotone design system for Flutter.
          </h1>
          <p className="mt-lg max-w-[640px] text-body-large text-text-secondary sm:text-title-medium sm:font-regular">
            Black, white and a neutral grey ramp — nothing else. {components.length} accessible, right-to-left-ready components, {patterns.length} screen patterns and the tokens behind them.
          </p>
          <div className="mt-xl flex flex-wrap justify-center gap-sm">
            <Link href="/docs" className="state-layer inline-flex h-[56px] items-center gap-sm rounded-control bg-action px-xl text-label-large text-on-action">
              Get started <Icon name="forward" size={20} />
            </Link>
            <Link href="/docs/components" className="state-layer inline-flex h-[56px] items-center rounded-control border border-text-primary px-xl text-label-large">
              Browse components
            </Link>
          </div>
          <div className="mt-xl w-full max-w-[560px] text-start">
            <CodeBlock lang="text" code={`/plugin marketplace add ayhambasheer-rgb/contrast\n/plugin install contrast@contrast`} />
          </div>
        </section>
        <section aria-label="Live components" className="mx-auto max-w-[1200px] px-lg pb-huge">
          <Showcase />
        </section>
        <section className="border-t border-border-subtle bg-surface">
          <div className="mx-auto grid max-w-[1200px] gap-xl px-lg py-huge md:grid-cols-3">
            {[
              ["palette", "Foundations", "Colour roles with live contrast ratios, the type scale, space, radius, motion and every semantic icon.", "/docs/foundations/colour"],
              ["layout", "Patterns", "Home, lists, detail, forms, checkout, chat and every empty/error/offline state in phone frames.", "/docs/patterns"],
              ["book", "Guidelines", "One-line rules for every component and pattern — what to do, and the known failures to avoid.", "/docs/guidelines/overview"],
            ].map(([i, t, d, h]) => (
              <Link key={t} href={h} className="state-layer flex flex-col gap-sm rounded-card p-lg">
                <Icon name={i as "palette"} size={32} />
                <span className="text-title-large">{t}</span>
                <span className="text-body-medium text-text-secondary">{d}</span>
              </Link>
            ))}
          </div>
        </section>
      </main>
      <SiteFooter />
    </>
  );
}
