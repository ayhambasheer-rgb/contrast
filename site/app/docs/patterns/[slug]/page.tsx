import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { getPattern, patterns } from "@/lib/docs/patterns";
import { getComponent } from "@/lib/docs/components";
import { PageHeader, Pager } from "@/components/docs/page";
import { PatternScreen } from "@/components/patterns/screens";

export function generateStaticParams() {
  return patterns.map((p) => ({ slug: p.slug }));
}
export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const p = getPattern(slug);
  return { title: p ? `${p.name} — Patterns` : "Patterns", description: p?.description };
}

export default async function PatternPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const p = getPattern(slug);
  if (!p) notFound();
  return (
    <>
      <PageHeader eyebrow="Patterns" title={p.name} description={p.description}>
        <div className="flex flex-wrap gap-xs">
          {p.uses.map((u) => {
            const c = getComponent(u);
            return c ? (
              <Link key={u} href={`/docs/components/${u}`} className="state-layer inline-flex h-[32px] items-center rounded-control border border-border-strong px-md text-label-medium">
                {c.name}
              </Link>
            ) : null;
          })}
        </div>
      </PageHeader>
      <PatternScreen slug={p.slug} name={p.name} />
      <Pager href={`/docs/patterns/${p.slug}`} />
    </>
  );
}
