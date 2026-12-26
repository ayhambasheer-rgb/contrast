import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { guidelineSections } from "@/lib/docs/guidelines";
import { Markdown } from "@/components/docs/markdown";
import { PageHeader, Pager } from "@/components/docs/page";

export function generateStaticParams() {
  return guidelineSections().map((s) => ({ slug: s.slug }));
}
export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const s = guidelineSections().find((x) => x.slug === slug);
  return { title: s ? `${s.title} — Guidelines` : "Guidelines" };
}

export default async function GuidelinePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const s = guidelineSections().find((x) => x.slug === slug);
  if (!s) notFound();
  return (
    <>
      <PageHeader
        eyebrow="Guidelines"
        title={s.slug === "overview" ? "Design guidelines" : s.title}
        description={s.slug === "overview" ? "Product-agnostic rules, one line each. Rendered from docs/GUIDELINES.md." : undefined}
      />
      <Markdown source={s.markdown} />
      <Pager href={`/docs/guidelines/${s.slug}`} />
    </>
  );
}
