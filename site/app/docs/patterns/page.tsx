import type { Metadata } from "next";
import Link from "next/link";
import { patterns } from "@/lib/docs/patterns";
import { PageHeader, Pager } from "@/components/docs/page";
import { PatternThumb } from "@/components/patterns/screens";

export const metadata: Metadata = { title: "Patterns" };

export default function PatternsIndex() {
  return (
    <>
      <PageHeader eyebrow="Patterns" title="Patterns" description="Full screens composed only from Contrast components, in a 393×852 phone frame. Every one is interactive and previews in light, dark, LTR and RTL." />
      <ul className="grid grid-cols-1 gap-md sm:grid-cols-2">
        {patterns.map((p) => (
          <li key={p.slug}>
            <Link href={`/docs/patterns/${p.slug}`} className="state-layer flex h-full gap-lg overflow-hidden rounded-card border border-border-subtle bg-surface p-lg">
              <div className="shrink-0 overflow-hidden rounded-[18px] bg-surface-muted">
                <PatternThumb slug={p.slug} />
              </div>
              <div className="flex flex-col gap-xs">
                <span className="text-title-medium">{p.name}</span>
                <span className="text-body-medium text-text-secondary">{p.description}</span>
              </div>
            </Link>
          </li>
        ))}
      </ul>
      <Pager href="/docs/patterns" />
    </>
  );
}
