import type { Metadata } from "next";
import { C, H2, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";

export const metadata: Metadata = { title: "Use with Claude Code" };

const parts = [
  ["Skill · contrast-design-system", "Loads automatically for Flutter UI work: rules, a picker for all 88 components, a token cheat sheet and a checklist, plus references Claude opens when needed — 13 screen templates, 14 recipes, Arabic/RTL, theming, anti-patterns and the full docs. Every code block compiles and is tested."],
  ["Guardrail hook", "After every Write/Edit of a .dart file in an app that depends on Contrast, runs contrast:check (~0.1s) and feeds violations — Material icons, hues, raw spacing/radii/fonts, left/right, unlabelled targets, a second primary button — back to Claude with the fix."],
  ["Contrast Studio", "/contrast:studio opens a wizard on your computer: it reads your brand, shows the system in it and generates it on a GitHub test branch."],
  ["Commands", "/contrast:setup · /contrast:screen <type> <Name> · /contrast:component <Name> · /contrast:audit [path] · /contrast:fix [path] · /contrast:states <screen> · /contrast:rtl [path]"],
  ["Reviewer agent · contrast-ui-reviewer", "A read-only UI/UX reviewer for what a linter cannot see: hierarchy, one primary action, every state, copy, accessibility, RTL, 48dp targets, text scaling, destructive safety. Returns file:line findings prioritised P0–P2."],
  ["Starter app", "plugin/templates/starter_app: a three-tab island app (Home, Orders with every state, Account) in light/dark and English/Arabic, with a widget test."],
];

export default function ClaudeCode() {
  return (
    <>
      <PageHeader eyebrow="Getting started" title="Use with Claude Code" description="Contrast ships as a Claude Code plugin — a workbench that teaches Claude the system, checks every Dart file it writes, and generates screens that already follow the rules." />
      <H2 id="install">Install</H2>
      <P className="mt-md">Inside Claude Code:</P>
      <CodeBlock className="mt-md" lang="text" code={`/plugin marketplace add ayhambasheer-rgb/contrast
/plugin install contrast@contrast`} />
      <P className="mt-md text-text-secondary">
        Or in one step: <C>/plugin install contrast --marketplace ayhambasheer-rgb/contrast</C>. From a shell: <C>claude plugin marketplace add ayhambasheer-rgb/contrast &amp;&amp; claude plugin install contrast@contrast</C>. Run <C>/reload-plugins</C> if asked.
      </P>
      <H2 id="parts">What you get</H2>
      <div className="mt-lg flex flex-col divide-y divide-border-subtle overflow-hidden rounded-card border border-border-subtle bg-surface">
        {parts.map(([t, d]) => (
          <div key={t} className="grid gap-xs p-lg md:grid-cols-[240px_1fr]">
            <p className="text-title-small">{t}</p>
            <p className="text-body-medium text-text-secondary">{d}</p>
          </div>
        ))}
      </div>
      <H2 id="quick-start">60-second quick start</H2>
      <ol className="mt-lg flex max-w-[760px] list-decimal flex-col gap-sm ps-xl text-body-large">
        <li>In an empty folder or an existing Flutter app, start <C>claude</C> and run <C>/contrast:setup</C>.</li>
        <li><C>/contrast:screen list Orders</C> — a searchable list with skeleton, empty, error and offline states and a widget test in LTR/RTL at 200% text.</li>
        <li>Ask for features in plain words (“add a checkout with a promo code”); the skill picks the components and the hook keeps the code on-system.</li>
        <li><C>/contrast:audit</C> before you ship.</li>
      </ol>
      <H2 id="checker">The checker</H2>
      <CodeBlock className="mt-md" lang="sh" code={`dart run contrast:check lib example/lib
# Suppress only with a reason:
# // contrast-ignore: rule-id — why`} />
      <H2 id="manage">Update, disable, uninstall</H2>
      <ul className="mt-lg flex max-w-[760px] list-disc flex-col gap-sm ps-xl text-body-large">
        <li>Update: <C>/plugin</C> → Marketplaces → contrast → Update marketplace, or <C>claude plugin update contrast@contrast</C>.</li>
        <li>Turn off just the hook: <C>CONTRAST_HOOK=off</C> (or <C>errors</C> for errors only).</li>
        <li>Disable / uninstall: <C>/plugin disable contrast@contrast</C> / <C>/plugin uninstall contrast@contrast</C>.</li>
      </ul>
      <H2 id="shadcn-mcp">shadcn MCP</H2>
      <P className="mt-md">
        The repository also configures the shadcn MCP server for Claude Code (<C>.mcp.json</C>, created with <C>npx shadcn@latest mcp init --client claude</C>), so Claude can browse and add components from this site&apos;s registry while working on the web.
      </P>
      <Pager href="/docs/claude-code" />
    </>
  );
}
