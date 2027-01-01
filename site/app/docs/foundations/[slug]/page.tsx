import type { Metadata } from "next";
import { notFound } from "next/navigation";
import tokens from "@/lib/generated/tokens.json";
import { foundations } from "@/lib/docs/nav";
import { contrastRatio } from "@/lib/docs/contrast";
import { C, Callout, DocText, H2, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";
import { Icon } from "@/components/contrast/icon";
import { MotionDemo, ReducedMotionNote } from "@/components/foundations/motion-demo";
import { TransitionDemo } from "@/components/foundations/transition-demo";
import { IconGrid } from "@/components/foundations/icon-grid";

const slugs = foundations.map((f) => f.href.split("/").pop()!);
export function generateStaticParams() {
  return slugs.map((slug) => ({ slug }));
}
export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  return { title: foundations.find((f) => f.href.endsWith(slug))?.title };
}

type Role = { hex: string; alpha: number; palette?: string };
const roles = tokens.roles as { light: Record<string, Role>; dark: Record<string, Role> };
const kebab = (s: string) => s.replace(/([a-z0-9])([A-Z])/g, "$1-$2").replace(/([a-z])([0-9])/g, "$1-$2").toLowerCase();
const show = (r: Role) => (r.alpha === 1 ? `${r.palette ? r.palette + " " : ""}${r.hex}` : `${r.hex} @ ${Math.round(r.alpha * 100)}%`);

function Swatch({ hex, alpha = 1, className = "" }: { hex: string; alpha?: number; className?: string }) {
  return (
    <span
      aria-hidden
      className={`inline-block shrink-0 rounded-md border border-border-subtle ${className}`}
      style={{ background: alpha === 1 ? hex : `rgb(0 0 0 / ${alpha})` }}
    />
  );
}

function Colour() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Colour" description="Black, white and a neutral grey ramp — nothing else. Hierarchy comes from weight and space, state from fill and stroke, status from icons and words." />
      <H2 id="palette">Palette</H2>
      <P className="mt-md text-text-secondary">Raw values. Components never read these; they read the semantic roles below, so light, dark and product overrides keep working.</P>
      <div className="mt-lg grid grid-cols-2 gap-md sm:grid-cols-3 md:grid-cols-4">
        {tokens.palette.map((p) => {
          const onW = contrastRatio(p.hex, "#FFFFFF");
          const onB = contrastRatio(p.hex, "#000000");
          return (
            <figure key={p.name} className="overflow-hidden rounded-card border border-border-subtle bg-surface">
              <div className="h-[88px] border-b border-border-subtle" style={{ background: p.hex }} />
              <figcaption className="flex flex-col gap-xxs p-md">
                <span className="text-title-small">{p.name}</span>
                <span className="font-mono text-[12px] text-text-secondary">{p.hex}</span>
                <span className="tabular text-[12px] text-text-secondary">
                  {onW.toFixed(2)}:1 on white · {onB.toFixed(2)}:1 on black
                </span>
              </figcaption>
            </figure>
          );
        })}
      </div>
      <H2 id="roles">Roles</H2>
      <P className="mt-md text-text-secondary">
        Read through <C>context.colors</C> in Flutter, and as CSS variables (<C>var(--text-primary)</C>) or Tailwind utilities (<C>text-text-primary</C>) on the web. Both themes come from the same roles.
      </P>
      <div className="mt-lg overflow-x-auto rounded-lg border border-border-subtle bg-surface">
        <table className="w-full min-w-[680px] border-collapse text-body-small">
          <thead className="bg-surface-sunken">
            <tr>
              {["Role", "Light", "Dark", "Use"].map((h) => (
                <th key={h} className="h-[40px] border-b border-border-subtle px-md text-start text-label-small uppercase text-text-secondary">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {Object.keys(roles.light).map((k) => (
              <tr key={k} className="border-b border-border-subtle align-top last:border-0">
                <td className="px-md py-sm">
                  <code className="font-mono text-[12.5px] font-semibold">{k}</code>
                  <div className="font-mono text-[11px] text-text-secondary">--{kebab(k)}</div>
                </td>
                {(["light", "dark"] as const).map((t) => (
                  <td key={t} className="px-md py-sm">
                    <span className="flex items-center gap-sm">
                      <Swatch hex={roles[t][k].hex} alpha={roles[t][k].alpha} className="size-[24px]" />
                      <span className="font-mono text-[12px]">{show(roles[t][k])}</span>
                    </span>
                  </td>
                ))}
                <td className="px-md py-sm text-text-secondary">
                  <DocText text={(tokens.roleDocs as Record<string, string>)[k] ?? ""} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <H2 id="contrast">Contrast ratios</H2>
      <P className="mt-md text-text-secondary">Measured live from the token values with the WCAG 2.x formula. Text needs 4.5:1, UI strokes 3:1. The Flutter test suite fails if any pair drops below its minimum.</P>
      <div className="mt-lg grid gap-md md:grid-cols-2">
        {(["light", "dark"] as const).map((t) => (
          <div key={t} className={`${t} overflow-hidden rounded-card border border-border-subtle bg-canvas text-text-primary`}>
            <p className="border-b border-border-subtle px-lg py-md text-title-small">{t === "light" ? "Light" : "Dark"}</p>
            <ul className="divide-y divide-border-subtle">
              {tokens.pairs.map((p) => {
                const fg = roles[t][p.fg].hex;
                const bg = roles[t][p.bg].hex;
                const r = contrastRatio(fg, bg);
                const pass = r >= p.min;
                return (
                  <li key={p.name} className="flex items-center gap-md px-lg py-sm">
                    <span className="flex size-[36px] shrink-0 items-center justify-center rounded-md border border-border-subtle text-label-medium" style={{ background: bg, color: fg }}>
                      Aa
                    </span>
                    <span className="min-w-0 flex-1 font-mono text-[12px]">{p.name}</span>
                    <span className="tabular text-label-medium">{r.toFixed(2)}:1</span>
                    <span className={`inline-flex h-[24px] items-center gap-xxs rounded-control px-sm text-label-small ${pass ? "bg-selected text-on-selected" : "border-2 border-status"}`}>
                      <Icon name={pass ? "check" : "error"} size={14} />
                      {p.min === 3 ? "UI 3:1" : "AA"} {pass ? "pass" : "fail"}
                    </span>
                  </li>
                );
              })}
            </ul>
          </div>
        ))}
      </div>
      <H2 id="no-hue">Why no hue</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-3">
        {[
          ["Hierarchy", "Type role first, then weight, then textSecondary. Space before surfaces before hairlines."],
          ["State", "A choice is a 1.5px ink outline, with a pale fill on small controls. Solid ink is the primary action, the current place and measured things. Focus and press are ink at 10%; nothing changes on hover."],
          ["Status", "Info and success: icon + words + hairline. Warning: a 2px outline. Error: 2px, a 4px leading bar, a bold title and a diamond icon."],
        ].map(([t, d]) => (
          <div key={t} className="rounded-card border border-border-subtle bg-surface p-lg">
            <p className="text-title-small">{t}</p>
            <p className="mt-xs text-body-medium text-text-secondary">{d}</p>
          </div>
        ))}
      </div>
    </>
  );
}

function Typography() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Typography" description="The 15 Material 3 roles, retuned for monotone: heavier titles and generous leading. Every line height is at least 1.4 so Arabic, Thai and Devanagari never clip." />
      <Callout title="System font">The family is the platform font (San Francisco, Roboto, Segoe). Swap it with <C>ContrastTypography.withFamily(&apos;Inter&apos;, fallback: [&apos;Noto Sans Arabic&apos;])</C>; the scale, weights and leading stay.</Callout>
      <H2 id="scale">Scale</H2>
      <div className="mt-lg divide-y divide-border-subtle overflow-hidden rounded-card border border-border-subtle bg-surface">
        {tokens.type.map((t) => (
          <div key={t.name} className="grid gap-sm px-lg py-md md:grid-cols-[200px_1fr] md:items-baseline">
            <div>
              <p className="font-mono text-label-medium">{t.name}</p>
              <p className="tabular text-[12px] text-text-secondary">
                {t.size} / {t.weight} / {t.lineHeight}
                {t.letterSpacing ? ` / ${t.letterSpacing}` : ""}
              </p>
            </div>
            <p className="truncate" title={t.doc} style={{ fontSize: t.size, fontWeight: t.weight, lineHeight: t.lineHeight, letterSpacing: t.letterSpacing }}>
              {t.name.startsWith("display") ? "Quiet essentials" : t.name.startsWith("headline") ? "Your order is on its way" : "Black, white and a neutral grey ramp — nothing else."}
            </p>
          </div>
        ))}
      </div>
      <H2 id="arabic">Arabic and tall scripts</H2>
      <div dir="rtl" lang="ar" className="mt-lg flex flex-col gap-md rounded-card border border-border-subtle bg-surface p-xl">
        <p className="text-headline-medium">طلبك في الطريق إليك</p>
        <p className="text-title-medium">الأسود والأبيض وتدرج رمادي محايد — لا شيء غير ذلك.</p>
        <p className="text-body-large">ارتفاع السطر لا يقل عن ١٫٤ حتى لا تُقص الحروف الطويلة في العربية والتايلاندية والديفاناغارية، ويبقى النص مقروءًا عند تكبيره إلى ٢٠٠٪.</p>
      </div>
      <H2 id="weights">Weights</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-4">
        {Object.entries(tokens.weights).map(([k, v]) => (
          <div key={k} className="rounded-card border border-border-subtle bg-surface p-lg">
            <p className="text-headline-small" style={{ fontWeight: v as number }}>Aa</p>
            <p className="mt-xs font-mono text-label-medium">{k}</p>
            <p className="text-body-small text-text-secondary">{v as number}</p>
          </div>
        ))}
      </div>
      <P className="mt-lg text-text-secondary">Emphasis without colour: <C>style.emphasized</C> steps one weight heavier; <C>style.tabular</C> aligns digits in prices, counts and tables.</P>
    </>
  );
}

function Spacing() {
  const steps = tokens.space.filter((s) => !s.alias && s.value > 0);
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Spacing" description="A 4/8 grid. Every padding, gap and margin is one of these steps; layouts use directional insets so they mirror in right-to-left." />
      <H2 id="scale">Scale</H2>
      <div className="mt-lg flex flex-col divide-y divide-border-subtle overflow-hidden rounded-card border border-border-subtle bg-surface">
        {steps.map((s) => (
          <div key={s.name} className="grid grid-cols-[110px_56px_1fr] items-center gap-md px-lg py-md sm:grid-cols-[140px_64px_1fr_2fr]">
            <code className="font-mono text-label-medium">ContrastSpace.{s.name}</code>
            <span className="tabular text-label-medium text-text-secondary">{s.value}px</span>
            <span className="h-[16px] rounded-sm bg-selected" style={{ width: s.value }} />
            <span className="hidden text-body-small text-text-secondary sm:block">{s.doc.replace(/^\d+ — /, "")}</span>
          </div>
        ))}
      </div>
      <H2 id="layout">Layout</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-3">
        {[
          ["16px", "Page margin on phones (ContrastSpace.page), card and field padding."],
          ["48px", "The minimum touch target on every interactive element."],
          ["640px", "The readable maximum content width on tablets and desktop."],
        ].map(([v, d]) => (
          <div key={v} className="rounded-card border border-border-subtle bg-surface p-lg">
            <p className="tabular text-headline-small">{v}</p>
            <p className="mt-xs text-body-medium text-text-secondary">{d}</p>
          </div>
        ))}
      </div>
    </>
  );
}

function Radius() {
  const sem = tokens.radius.filter((r) => r.alias);
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Radius & shape" description="Two shape families. Pills for every single-line control; rounded rectangles for containers of unknown height — a stadium on a tall box reads as a blob." />
      <H2 id="families">Pill vs container</H2>
      <div className="mt-lg grid gap-md md:grid-cols-2">
        <div className="rounded-card border border-border-subtle bg-surface p-xl">
          <p className="text-title-small">Pills — controls</p>
          <div className="mt-lg flex flex-wrap gap-sm">
            {["Button", "Chip", "Segment", "Search", "Tag", "Tab"].map((l, i) => (
              <span key={l} className={`inline-flex h-[40px] items-center rounded-control px-lg text-label-large ${i === 0 ? "bg-action text-on-action" : "border border-border-subtle"}`}>{l}</span>
            ))}
          </div>
          <p className="mt-lg text-body-small text-text-secondary">ContrastRadius.control = full (999)</p>
        </div>
        <div className="rounded-card border border-border-subtle bg-surface p-xl">
          <p className="text-title-small">Rounded rectangles — containers</p>
          <div className="mt-lg flex flex-wrap items-end gap-md">
            {[["Menu", 8, 56], ["Field", 12, 64], ["Card", 20, 80], ["Dialog", 28, 96]].map(([l, r, s]) => (
              <span key={l as string} className="flex flex-col items-center gap-xs">
                <span className="border-2 border-border-selected bg-surface-muted" style={{ width: s as number, height: s as number, borderRadius: r as number }} />
                <span className="text-label-small">{l} · {r}</span>
              </span>
            ))}
          </div>
        </div>
      </div>
      <H2 id="steps">Steps</H2>
      <div className="mt-lg grid grid-cols-2 gap-md sm:grid-cols-4">
        {tokens.radius.filter((r) => !r.alias).map((r) => (
          <div key={r.name} className="flex flex-col items-center gap-sm rounded-card border border-border-subtle bg-surface p-lg">
            <span className="size-[64px] border-2 border-border-selected" style={{ borderRadius: Math.min(r.value, 32) }} />
            <code className="font-mono text-label-medium">{r.name}</code>
            <span className="tabular text-body-small text-text-secondary">{r.value === 999 ? "full" : `${r.value}px`}</span>
          </div>
        ))}
      </div>
      <H2 id="semantic">Semantic radii</H2>
      <ul className="mt-lg divide-y divide-border-subtle overflow-hidden rounded-card border border-border-subtle bg-surface">
        {sem.map((r) => (
          <li key={r.name} className="grid gap-xs px-lg py-md sm:grid-cols-[160px_80px_1fr]">
            <code className="font-mono text-label-medium">{r.name}</code>
            <span className="tabular text-label-medium text-text-secondary">{r.alias} · {r.value === 999 ? "full" : r.value}</span>
            <span className="text-body-small text-text-secondary"><DocText text={r.doc.replace(/\[(\w+)\]/g, "`$1`")} /></span>
          </li>
        ))}
      </ul>
      <Callout title="Focus rings follow the shape">The 2px inverse ring sits 2px outside the control and takes its radius: round for pills and icon buttons, 20px around cards.</Callout>
    </>
  );
}

function Elevation() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Elevation" description="Contrast is flat. Surfaces separate by a hairline or a surface step, never by shadow. Only things that float — menus, toasts, dialogs, sheets, the navigation island — cast one soft shadow, and in dark theme even they use an outline." />
      <H2 id="levels">Levels</H2>
      <div className="mt-lg grid gap-md md:grid-cols-2">
        {(["light", "dark"] as const).map((t) => (
          <div key={t} className={`${t} grid grid-cols-2 gap-lg rounded-card border border-border-subtle bg-canvas p-xl text-text-primary`}>
            <div className="flex h-[120px] flex-col justify-end rounded-card border border-border-subtle bg-surface p-lg">
              <p className="text-title-small">flat · 0</p>
              <p className="text-body-small text-text-secondary">Cards, bars, buttons</p>
            </div>
            <div className="flex h-[120px] flex-col justify-end rounded-menu border border-[var(--border-floating)] bg-surface p-lg shadow-floating">
              <p className="text-title-small">floating · 3</p>
              <p className="text-body-small text-text-secondary">{t === "light" ? `0 ${tokens.shadow.y}px ${tokens.shadow.blur}px · 12%` : "borderSubtle outline"}</p>
            </div>
          </div>
        ))}
      </div>
      <H2 id="tokens">Tokens</H2>
      <CodeBlock className="mt-lg" code={`ContrastElevation.flat      // 0 — everything on the page\nContrastElevation.floating  // 3 — menus, dialogs, sheets, toasts\nContrastElevation.floatingShadow(colors) // one soft shadow in light, none in dark\nContrastElevation.floatingBorder(colors) // a borderSubtle outline in dark`} />
    </>
  );
}

function Stroke() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Stroke" description="In a monotone system stroke weight is a signal: 1px is structure, 1.5px means “chosen”, 2px means “look here” — focused, in error, destructive." />
      <H2 id="widths">Widths</H2>
      <div className="mt-lg grid gap-md sm:grid-cols-2">
        {tokens.stroke.map((s) => (
          <div key={s.name} className="flex items-center gap-lg rounded-card border border-border-subtle bg-surface p-lg">
            {s.name === "focus" || s.name === "focusGap" ? (
              <span className="inline-flex h-[40px] w-[96px] items-center justify-center rounded-control bg-action text-label-medium text-on-action outline-2 outline-offset-2 outline-focus" style={{ outlineStyle: "solid" }}>Focus</span>
            ) : s.name === "bar" ? (
              <span className="flex h-[56px] w-[96px] overflow-hidden rounded-container border-2 border-border-selected"><span className="w-[4px] bg-status" /></span>
            ) : (
              <span className="h-[56px] w-[96px] rounded-container border-border-selected" style={{ borderWidth: s.value, borderStyle: "solid", borderColor: s.value === 1 ? "var(--border-strong)" : undefined }} />
            )}
            <div>
              <p className="font-mono text-label-medium">{s.name} · {s.value}px</p>
              <p className="text-body-small text-text-secondary">{s.doc.replace(/^\d+ — /, "")}</p>
            </div>
          </div>
        ))}
      </div>
    </>
  );
}

function Motion() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Motion" description="Short, functional, never decorative. Motion explains a change of state or place; it never delays anyone. Every duration goes through ContrastMotion.of, which returns zero under reduce motion." />
      <ReducedMotionNote />
      <H2 id="durations">Durations</H2>
      <div className="mt-lg flex flex-col gap-md">
        {tokens.motion.filter((m) => m.ms > 0 && m.ms <= 1200).map((m) => (
          <MotionDemo key={m.name} name={m.name} ms={m.ms} curve={tokens.curves[0].css} label={m.doc} />
        ))}
      </div>
      <H2 id="curves">Curves</H2>
      <div className="mt-lg flex flex-col gap-md">
        {tokens.curves.map((c) => (
          <MotionDemo key={c.name} name={c.name} ms={c.name === "spring" ? tokens.springRun : 600} curve={c.css} label={`${c.flutter} — ${c.doc}`} />
        ))}
      </div>
      <H2 id="pages">Moving between pages</H2>
      <P className="mt-md">The movement says how two pages relate. Anything that is none of these pushes a route and keeps the platform’s own transition.</P>
      <div className="mt-lg grid gap-lg lg:grid-cols-3">
        <TransitionDemo title="A card opens its own page" text="It grows into the page, and shrinks back to its place." kind="open" />
        <TransitionDemo title="The next step" text="Forward comes from the end side, back from the start. Mirrored in right-to-left." kind="step" />
        <TransitionDemo title="Another section" text="One fades out, the next fades in. Each keeps its scroll position." kind="tab" />
      </div>
      <CodeBlock className="mt-lg" code={`// A card that opens its own page
ContrastOpenCard<void>(
  cardBuilder: (context, open) => ContrastCard(onTap: open, child: summary),
  pageBuilder: (context, close) => ContrastListPage(title: 'Order', onBack: close, children: details),
)

// Steps of a flow, under a ContrastStepIndicator
ContrastStepSwitcher(index: step, child: steps[step])

// The pages behind the bottom navigation
ContrastTabSwitcher(index: tab, children: const [Home(), Orders(), Account()])

// A mark of your own that slides between places
ContrastSpringBuilder(
  value: selected.toDouble(),
  builder: (context, at, mark) => Align(alignment: AlignmentDirectional(at, 0), child: mark),
  child: mark,
)`} />
      <H2 id="still">What never moves</H2>
      <P className="mt-md">Carousels wait for a hand, skeletons are one flat, still tone, and nothing changes on hover. A toast stays <C>toast</C> (3s), or <C>toastWithAction</C> (5s) when it carries an action.</P>
    </>
  );
}

function Icons() {
  return (
    <>
      <PageHeader eyebrow="Foundations" title="Icons" description="Hugeicons stroke-rounded, named by meaning rather than shape, so a product can remap the whole set. One stroke weight at every size; directional icons mirror in RTL. Click an icon to copy its Dart name." />
      <CodeBlock code={`ContrastIcon(ContrastIcons.search)                    // 24, decorative\nContrastIcon(ContrastIcons.info, semanticLabel: 'Info') // announced\n// One-offs: ContrastIcon(HugeIcons.strokeRoundedX) — promote it once used twice.`} />
      <H2 id="set">The set</H2>
      <div className="mt-lg">
        <IconGrid />
      </div>
    </>
  );
}

const pages: Record<string, () => React.ReactNode> = { colour: Colour, typography: Typography, spacing: Spacing, radius: Radius, elevation: Elevation, stroke: Stroke, motion: Motion, icons: Icons };

export default async function FoundationPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const Page = pages[slug];
  if (!Page) notFound();
  return (
    <>
      <Page />
      <Pager href={`/docs/foundations/${slug}`} />
    </>
  );
}
