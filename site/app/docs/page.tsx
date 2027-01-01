import type { Metadata } from "next";
import Link from "next/link";
import { C, H2, P, PageHeader, Pager } from "@/components/docs/page";
import { Icon, type ContrastIconName } from "@/components/contrast/icon";
import { components } from "@/lib/docs/components";
import { contrastIcons } from "@/lib/generated/icons";

export const metadata: Metadata = { title: "Introduction" };

const principles: [ContrastIconName, string, string][] = [
  ["layout", "Clarity over decoration", "Every element earns its place by helping someone finish a task."],
  ["palette", "Hierarchy by weight, size and space", "With no hue to lean on, type weight, size and whitespace carry importance."],
  ["check", "State by fill and stroke", "A choice is a 1.5px ink outline; solid ink is kept for the primary action and the current place. An idle control has a 1px grey edge."],
  ["info", "Status by icon and words", "Errors, warnings, successes and info always have an icon and a sentence, never just a tint."],
  ["forward", "One primary action per view", "If two actions compete, one of them is secondary."],
  ["person", "Accessible by construction", "Every ink/surface pair meets WCAG 2.2 AA, every target is 48px, every control has a name."],
  ["language", "Ready for every language", "Layouts mirror in RTL, text wraps at 200%, line heights fit tall scripts."],
  ["time", "Calm motion", "Motion explains change; it never decorates or delays."],
];

export default function Introduction() {
  return (
    <>
      <PageHeader
        eyebrow="Getting started"
        title="Introduction"
        description="Contrast is a monotone baseline design system for Flutter mobile apps. Black, white and a neutral grey ramp — nothing else. It gives any product a clean, accessible, right-to-left-ready starting point that it can extend without breaking."
      >
        <div className="flex flex-wrap gap-sm pt-xs">
          <Link href="/docs/getting-started" className="state-layer inline-flex h-[48px] items-center gap-sm rounded-control bg-action px-xl text-label-large text-on-action">
            Get started <Icon name="forward" size={20} />
          </Link>
          <Link href="/docs/components" className="state-layer inline-flex h-[48px] items-center rounded-control border border-text-primary px-xl text-label-large">
            Browse {components.length} components
          </Link>
        </div>
      </PageHeader>

      <H2 id="what">What it is</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-2 lg:grid-cols-4">
        {[
          [String(components.length), "components"],
          ["220", "tokens"],
          [String(Object.keys(contrastIcons).length), "semantic icons"],
          ["1,117", "package tests"],
        ].map(([n, l]) => (
          <div key={l} className="rounded-card border border-border-subtle bg-surface p-lg">
            <p className="tabular text-headline-large">{n}</p>
            <p className="text-body-medium text-text-secondary">{l}</p>
          </div>
        ))}
      </div>
      <P className="mt-lg">
        A Flutter package (<C>package:contrast</C>) with Material 3 underneath: <C>ContrastTheme.material()</C> returns a complete <C>ThemeData</C>, so plain Material widgets look right too. A guardrail checker (<C>dart run contrast:check</C>) and a Claude Code plugin keep every screen on-system. This site previews every component, token and pattern as faithful React ports — and embeds the real Flutter gallery.
      </P>

      <H2 id="principles">Principles</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-2">
        {principles.map(([i, t, d]) => (
          <div key={t} className="flex gap-md rounded-card border border-border-subtle bg-surface p-lg">
            <Icon name={i} className="mt-xxs" />
            <div>
              <p className="text-title-small">{t}</p>
              <p className="mt-xxs text-body-medium text-text-secondary">{d}</p>
            </div>
          </div>
        ))}
      </div>

      <H2 id="monotone">Why monotone</H2>
      <P className="mt-md">
        Colour is the first thing products reach for to say “selected”, “error” or “click here” — and the first thing that fails: for people with colour-vision deficiencies, in sunlight, in grayscale modes, on cheap screens, and the moment a brand colour collides with a status colour. Contrast removes the crutch. With no hue available, every meaning must be carried by something that survives all of those conditions: an icon, a word, a weight, a stroke.
      </P>
      <div className="mt-lg grid gap-md md:grid-cols-3">
        <div className="rounded-card border border-border-subtle bg-surface p-lg">
          <p className="text-label-small uppercase text-text-secondary">Selected</p>
          <div className="mt-md flex gap-sm">
            <span className="inline-flex h-[32px] items-center gap-xs rounded-control border-[1.5px] border-border-selected bg-surface-selected px-md text-label-large"><Icon name="check" size={18} />Day</span>
            <span className="inline-flex h-[32px] items-center rounded-control border border-border-subtle px-lg text-label-large">Week</span>
          </div>
        </div>
        <div className="rounded-card border border-border-subtle bg-surface p-lg">
          <p className="text-label-small uppercase text-text-secondary">Error</p>
          <div className="mt-md flex overflow-hidden rounded-container border-2 border-border-selected">
            <span className="w-[4px] bg-status" />
            <p className="flex items-center gap-sm p-sm text-label-medium font-bold"><Icon name="error" size={18} /> Payment failed</p>
          </div>
        </div>
        <div className="rounded-card border border-border-subtle bg-surface p-lg">
          <p className="text-label-small uppercase text-text-secondary">Focus</p>
          <div className="mt-md">
            <span className="inline-flex h-[36px] items-center rounded-control bg-action px-lg text-label-medium text-on-action outline-2 outline-offset-2 outline-focus [outline-style:solid]">Continue</span>
          </div>
        </div>
      </div>
      <P className="mt-lg">
        Products add identity on top through documented extension points — a brand accent in a <C>ThemeExtension</C> for brand moments only — while selection, focus, status and disabled stay on Contrast roles. See{" "}
        <Link className="underline underline-offset-4" href="/docs/guidelines/theming-extending">Theming & extending</Link>.
      </P>
      <Pager href="/docs" />
    </>
  );
}
