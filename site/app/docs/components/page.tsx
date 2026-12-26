import type { Metadata } from "next";
import Link from "next/link";
import { categories, components } from "@/lib/docs/components";
import { H2, PageHeader, Pager } from "@/components/docs/page";

export const metadata: Metadata = { title: "Components" };

export default function ComponentsIndex() {
  return (
    <>
      <PageHeader eyebrow="Components" title="Components" description={`All ${components.length} components of package:contrast, each with live previews of every variant and state, its Flutter API and its guidelines. Pills for single-line controls, rounded rectangles for containers.`} />
      {categories.map((cat) => {
        const id = cat.toLowerCase().replace(/[^a-z]+/g, "-");
        const list = components.filter((c) => c.category === cat);
        return (
          <section key={cat}>
            <H2 id={id}>
              {cat} <span className="text-text-secondary">· {list.length}</span>
            </H2>
            <ul className="mt-lg grid gap-sm sm:grid-cols-2 lg:grid-cols-3">
              {list.map((c) => (
                <li key={c.slug}>
                  <Link href={`/docs/components/${c.slug}`} className="state-layer flex h-full flex-col gap-xxs rounded-card border border-border-subtle bg-surface p-lg">
                    <span className="text-title-small">{c.name}</span>
                    <span className="font-mono text-[12px] text-text-secondary">{c.dart[0]}</span>
                  </Link>
                </li>
              ))}
            </ul>
          </section>
        );
      })}
      <Pager href="/docs/components" />
    </>
  );
}
