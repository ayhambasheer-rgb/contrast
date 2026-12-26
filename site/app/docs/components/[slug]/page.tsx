import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "next/link";
import { components, getComponent } from "@/lib/docs/components";
import { getApi, type ApiClass } from "@/lib/docs/api";
import { componentGuideline } from "@/lib/docs/guidelines";
import { patterns } from "@/lib/docs/patterns";
import { ComponentPreview } from "@/components/docs/component-preview";
import { CodeBlock } from "@/components/docs/code-block";
import { ApiTable } from "@/components/docs/api-table";
import { DocText, H2, PageHeader, Pager } from "@/components/docs/page";
import { Demo } from "@/components/demos/registry";
import { Icon } from "@/components/contrast/icon";
import { cap } from "@/lib/docs/contrast";

export function generateStaticParams() {
  return components.map((c) => ({ slug: c.slug }));
}

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const c = getComponent(slug);
  if (!c) return {};
  const a = getApi(c.dart[0]) as ApiClass | undefined;
  return { title: c.name, description: a?.summary };
}

export default async function ComponentPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const c = getComponent(slug);
  if (!c) notFound();
  const a = getApi(c.dart[0]) as ApiClass | undefined;
  const rules = c.guideline ? componentGuideline(c.guideline) : null;
  const usedIn = patterns.filter((p) => p.uses.includes(c.slug));
  const tokens = a?.tokens?.match(/`[^`]+`/g)?.map((t) => t.slice(1, -1)) ?? [];
  return (
    <>
      <PageHeader eyebrow={`Components · ${c.category}`} title={c.name} description={a ? <DocText text={a.summary.replace(/:$/, ".")} /> : undefined}>
        <div className="flex flex-wrap items-center gap-sm">
          <span className="inline-flex h-[32px] items-center gap-xs rounded-control border border-border-subtle bg-surface px-md font-mono text-[12.5px]">
            <span className="text-text-secondary">Flutter</span> {c.dart[0]}
          </span>
          <span className="inline-flex h-[32px] items-center gap-xs rounded-control border border-border-subtle bg-surface px-md font-mono text-[12.5px]">
            <span className="text-text-secondary">React</span> {`<${c.react}>`}
          </span>
          <span className="inline-flex h-[32px] items-center gap-xs rounded-control border border-border-subtle bg-surface px-md font-mono text-[12.5px]">
            <span className="text-text-secondary">Source</span> lib/src/components/{a?.file}
          </span>
        </div>
      </PageHeader>

      {(a?.useFor || a?.dontUseFor) && (
        <div className="grid gap-md sm:grid-cols-2">
          {a?.useFor && (
            <div className="rounded-card border border-border-subtle bg-surface p-lg">
              <p className="flex items-center gap-sm text-title-small">
                <Icon name="success" size={20} /> Use for
              </p>
              <p className="mt-sm text-body-medium">
                <DocText text={cap(a.useFor)} />
              </p>
            </div>
          )}
          {a?.dontUseFor && (
            <div className="rounded-card border border-border-subtle bg-surface p-lg">
              <p className="flex items-center gap-sm text-title-small">
                <Icon name="error" size={20} /> Don’t use for
              </p>
              <p className="mt-sm text-body-medium">
                <DocText text={cap(a.dontUseFor)} />
              </p>
            </div>
          )}
        </div>
      )}

      <H2 id="examples">Examples</H2>
      <div className="mt-lg flex flex-col gap-xxl">
        {c.demos.map((demo) => (
          <ComponentPreview
            key={demo.id}
            id={`example-${demo.id}`}
            title={demo.title}
            description={demo.description}
            layout={demo.layout}
            code={<CodeBlock code={demo.code} lang="dart" />}
          >
            <Demo id={`${c.slug}:${demo.id}`} />
          </ComponentPreview>
        ))}
      </div>

      {(a?.anatomy || a?.states || a?.notes) && (
        <>
          <H2 id="anatomy">Anatomy & states</H2>
          <dl className="mt-lg flex flex-col gap-lg">
            {a?.anatomy && (
              <div className="flex flex-col gap-xs">
                <dt className="text-title-small">Anatomy</dt>
                <dd className="max-w-[760px] text-body-large leading-body">
                  <DocText text={cap(a.anatomy)} />
                </dd>
              </div>
            )}
            {a?.states && (
              <div className="flex flex-col gap-xs">
                <dt className="text-title-small">States</dt>
                <dd className="max-w-[760px] text-body-large leading-body">
                  <DocText text={cap(a.states)} />
                </dd>
              </div>
            )}
            {a?.notes?.map((n, i) => (
              <dd key={i} className="max-w-[760px] whitespace-pre-line text-body-large leading-body">
                <DocText text={n.replace(/^\* /gm, "• ").replace(/\n {2}/g, " ")} />
              </dd>
            ))}
            {tokens.length > 0 && (
              <div className="flex flex-col gap-sm">
                <dt className="text-title-small">Tokens</dt>
                <dd className="flex flex-wrap gap-xs">
                  {tokens.map((t) => (
                    <code key={t} className="rounded-control bg-surface-muted px-sm py-xxs font-mono text-[12px]">
                      {t}
                    </code>
                  ))}
                </dd>
              </div>
            )}
          </dl>
        </>
      )}

      <H2 id="api">API</H2>
      <p className="mt-md text-body-medium text-text-secondary">Extracted from the Dart source of package:contrast.</p>
      <div className="mt-lg flex flex-col gap-xl">
        {c.dart.map((n) => (
          <ApiTable key={n} name={n} />
        ))}
      </div>

      {rules && (rules.dos.length > 0 || rules.donts.length > 0 || rules.intro.length > 0) && (
        <>
          <H2 id="guidelines">Guidelines</H2>
          {rules.intro.length > 0 && (
            <ul className="mt-lg flex max-w-[760px] list-disc flex-col gap-sm ps-xl text-body-large">
              {rules.intro.map((r, i) => (
                <li key={i}>
                  <DocText text={r} />
                </li>
              ))}
            </ul>
          )}
          <div className="mt-lg grid gap-md md:grid-cols-2">
            {rules.dos.length > 0 && (
              <div className="rounded-card border border-border-subtle bg-surface p-lg">
                <p className="flex items-center gap-sm border-b border-border-subtle pb-sm text-title-small">
                  <Icon name="success" size={20} /> Do
                </p>
                <ul className="mt-md flex flex-col gap-md">
                  {rules.dos.map((r, i) => (
                    <li key={i} className="flex gap-sm text-body-medium">
                      <Icon name="check" size={18} className="mt-[2px]" />
                      <span>
                        <DocText text={cap(r)} />
                      </span>
                    </li>
                  ))}
                </ul>
              </div>
            )}
            {rules.donts.length > 0 && (
              <div className="rounded-card border-2 border-border-selected bg-surface p-lg">
                <p className="flex items-center gap-sm border-b border-border-subtle pb-sm text-title-small font-bold">
                  <Icon name="error" size={20} /> Don’t
                </p>
                <ul className="mt-md flex flex-col gap-md">
                  {rules.donts.map((r, i) => (
                    <li key={i} className="flex gap-sm text-body-medium">
                      <Icon name="close" size={18} className="mt-[2px]" />
                      <span>
                        <DocText text={cap(r)} />
                      </span>
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </div>
          <p className="mt-md text-body-small text-text-secondary">
            From{" "}
            <Link href="/docs/guidelines/components" className="underline underline-offset-4">
              Guidelines › Components › {c.guideline}
            </Link>
            .
          </p>
        </>
      )}

      {usedIn.length > 0 && (
        <>
          <H2 id="used-in">Used in patterns</H2>
          <div className="mt-lg flex flex-wrap gap-sm">
            {usedIn.map((p) => (
              <Link key={p.slug} href={`/docs/patterns/${p.slug}`} className="state-layer inline-flex h-[36px] items-center gap-xs rounded-control border border-border-strong px-md text-label-medium">
                <Icon name="layout" size={18} /> {p.name}
              </Link>
            ))}
          </div>
        </>
      )}
      <Pager href={`/docs/components/${c.slug}`} />
    </>
  );
}
