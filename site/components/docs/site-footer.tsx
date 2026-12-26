import { GITHUB, VERSION } from "@/lib/site";

export function SiteFooter() {
  return (
    <footer className="border-t border-border-subtle">
      <div className="mx-auto flex max-w-[1440px] flex-wrap items-center justify-between gap-md px-lg py-xl text-body-small text-text-secondary lg:px-xl">
        <p>
          Contrast {VERSION} · MIT · Built with{" "}
          <a className="underline underline-offset-4 hover:text-text-primary" href="https://ui.shadcn.com" target="_blank" rel="noreferrer">
            shadcn/ui
          </a>{" "}
          and{" "}
          <a className="underline underline-offset-4 hover:text-text-primary" href="https://hugeicons.com" target="_blank" rel="noreferrer">
            Hugeicons
          </a>
          .
        </p>
        <a className="underline underline-offset-4 hover:text-text-primary" href={GITHUB} target="_blank" rel="noreferrer">
          Source on GitHub
        </a>
      </div>
    </footer>
  );
}
