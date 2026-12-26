import { SiteHeader } from "@/components/docs/site-header";
import { SidebarNav } from "@/components/docs/sidebar";
import { TableOfContents } from "@/components/docs/toc";
import { SiteFooter } from "@/components/docs/site-footer";

export default function DocsLayout({ children }: { children: React.ReactNode }) {
  return (
    <>
      <SiteHeader />
      <div className="mx-auto flex max-w-[1440px] gap-xl px-lg lg:px-xl">
        <aside className="sticky top-[64px] hidden h-[calc(100dvh-64px)] w-[248px] shrink-0 overflow-y-auto pt-xl pe-xs lg:block [scrollbar-width:thin]">
          <SidebarNav />
        </aside>
        <main id="main" className="min-w-0 flex-1 pt-xl pb-huge lg:pt-xxl">
          <article className="mx-auto max-w-[880px]">{children}</article>
        </main>
        <aside className="sticky top-[64px] hidden h-[calc(100dvh-64px)] w-[200px] shrink-0 overflow-y-auto pt-xxl xl:block">
          <TableOfContents />
        </aside>
      </div>
      <SiteFooter />
    </>
  );
}
