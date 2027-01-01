import type { Metadata } from "next";
import { C, Callout, H2, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";
import { ARTIFACT } from "@/lib/site";

export const metadata: Metadata = { title: "Contrast Studio" };

const steps = [
  ["Brand", "Drop a logo, name your website or read the project you are in. The colours, the font and the name are found for you."],
  ["Colour", "Choose where your colour appears: brand moments only, or the main button too. Every pair is measured as you choose."],
  ["Type", "Pick a font, and one for Arabic. Sizes and weights stay Contrast’s, so screens keep their order."],
  ["Project", "Use this GitHub project, start a new one, or keep everything on your computer."],
];

const files = [
  ["design/brand.json", "The brand. Change it here or in the wizard, then generate again."],
  ["lib/design_system/brand.dart", "Brand.lightTheme, Brand.darkTheme, BrandAccent and BrandLogo."],
  ["lib/design_system/preview.dart", "The design system as an app you can run."],
  ["design/tokens.json", "The same values for Figma and other tools, in the Design Tokens format."],
  ["test/design_system_test.dart", "Fails if a change makes something hard to read."],
  ["assets/", "Your logo and the font files, so the app does not need the network."],
];

const Rows = ({ rows }: { rows: string[][] }) => (
  <div className="mt-lg flex flex-col divide-y divide-border-subtle overflow-hidden rounded-card border border-border-subtle bg-surface">
    {rows.map(([t, d]) => (
      <div key={t} className="grid gap-xs p-lg md:grid-cols-[240px_1fr]">
        <p className={t.includes("/") ? "font-mono text-label-medium" : "text-title-small"}>{t}</p>
        <p className="text-body-medium text-text-secondary">{d}</p>
      </div>
    ))}
  </div>
);

export default function StudioPage() {
  return (
    <>
      <PageHeader eyebrow="Getting started" title="Contrast Studio" description="See the design system in your own brand, and generate it. A wizard on your computer does the looking; Claude Code does the project work." />
      {!ARTIFACT && (
        // eslint-disable-next-line @next/next/no-img-element -- the site is a static export
        <img src="/studio.png" width={2160} height={1350} alt="The wizard: a brand colour on the left, the system in that brand on two phones, light and dark" className="mt-lg h-auto w-full rounded-card border border-border-subtle" />
      )}
      <H2 id="start">Start it</H2>
      <P className="mt-md">In Claude Code, with the Contrast plugin installed, in your app’s folder or an empty one:</P>
      <CodeBlock className="mt-md" lang="text" code="/contrast:studio" />
      <P className="mt-md text-text-secondary">
        The wizard opens in your browser. Without Claude Code, run <C>dart run contrast:studio</C> in a Flutter project.
      </P>
      <H2 id="steps">Four steps</H2>
      <Rows rows={steps} />
      <H2 id="generate">Generate with Claude</H2>
      <P className="mt-md">The button hands your choices back to Claude Code, which was waiting for them. It creates a test branch, writes the files, puts the brand in your app, runs the checks and opens a draft pull request. Each step appears in the wizard. Your main branch is not touched, and nothing is merged until you say so.</P>
      <Rows rows={files} />
      <P className="mt-lg">Then run it as a real app:</P>
      <CodeBlock className="mt-md" lang="sh" code="flutter run -t lib/design_system/preview.dart" />
      <H2 id="readable">It stays readable</H2>
      <P className="mt-md">Your colour is kept exact. If the main button would be hard to find on the page, only the button moves, as little as it must, and the wizard says so. Status, selection and focus stay black and white, so the app works for people who cannot see the colour.</P>
      <Callout title="What leaves your computer">
        The wizard’s server answers only to the page it opened. It uses the network for two things: reading the website you name, and Google Fonts. GitHub is Claude Code’s part, and follows what you chose in step four.
      </Callout>
      <Pager href="/docs/studio" />
    </>
  );
}
