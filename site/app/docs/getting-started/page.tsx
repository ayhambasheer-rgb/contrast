import type { Metadata } from "next";
import { C, Callout, H2, H3, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";
import { ARTIFACT, RELEASE_REF, VERSION } from "@/lib/site";

export const metadata: Metadata = { title: "Installation" };

export default function GettingStarted() {
  return (
    <>
      <PageHeader eyebrow="Getting started" title="Installation" description="Add Contrast to a Flutter app, wrap it in the Contrast themes, and build with tokens and components. Requires Flutter ≥ 3.35 / Dart ≥ 3.8." />

      <H2 id="flutter">1. Add the dependency</H2>
      <P className="mt-md">Contrast is installed from Git. Pin <C>ref:</C> to a release tag for reproducible builds.</P>
      <CodeBlock className="mt-md" lang="yaml" title="pubspec.yaml" code={`dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: ${RELEASE_REF}  # ${VERSION}; use main for unreleased changes
  flutter_localizations:
    sdk: flutter`} />
      <CodeBlock className="mt-md" lang="sh" code={`flutter pub get`} />

      <H2 id="theme">2. Wrap the app in ContrastTheme</H2>
      <P className="mt-md">
        <C>ContrastTheme.material()</C> returns a complete Material 3 <C>ThemeData</C> with the Contrast extension attached — light and dark from the same roles.
      </P>
      <CodeBlock className="mt-md" title="lib/main.dart" code={`import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    theme: ContrastTheme.material(ContrastTheme.light),
    darkTheme: ContrastTheme.material(ContrastTheme.dark),
    home: const Home(),
  ),
);

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true, // content scrolls under the floating island
    appBar: const ContrastTopBar(title: 'Home'),
    bottomNavigationBar: ContrastBottomNav(
      selectedIndex: 0,
      onSelected: (_) {},
      destinations: const [
        ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
        ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
        ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ContrastNotice(
            status: ContrastStatus.info,
            message: 'Welcome. This is Contrast.',
          ),
          ContrastSpace.gapLg,
          const ContrastTextField(label: 'Email', hint: 'name@example.com'),
          ContrastSpace.gapXl,
          ContrastButton(label: 'Continue', expand: true, onPressed: () {}),
        ],
      ),
    ),
  );
}`} />

      <H2 id="tokens">3. Read tokens, never values</H2>
      <P className="mt-md">Inside widgets, read roles and steps from the theme:</P>
      <CodeBlock className="mt-md" code={`context.colors.textSecondary
context.type.titleMedium
ContrastSpace.lg
ContrastRadius.cardAll
ContrastShape.pill
ContrastIcon(ContrastIcons.search)
ContrastMotion.of(context, ContrastMotion.normal)`} />
      <Callout title="Icons">
        Always <C>ContrastIcon(ContrastIcons.x)</C>. Never <C>Icon(Icons.x)</C>; for a glyph not in the set use <C>ContrastIcon(HugeIcons.strokeRoundedX)</C> and promote it once it is used twice.
      </Callout>

      <H2 id="theming">4. Theme it</H2>
      <P className="mt-md">Change roles and type, never components:</P>
      <CodeBlock className="mt-md" code={`final theme = ContrastTheme.light.copyWith(
  typography: ContrastTypography.withFamily('Inter', fallback: ['Noto Sans Arabic']),
  colors: ContrastColors.light.copyWith(canvas: const Color(0xFFF7F7F7)),
);
MaterialApp(theme: ContrastTheme.material(theme));`} />

      <H2 id="ci">5. Guardrails in CI</H2>
      <CodeBlock className="mt-md" lang="sh" code={`dart run contrast:check lib              # exit 1 on errors
dart run contrast:check --json lib       # machine-readable
dart run contrast:check --list-rules     # the 19 rules`} />

      <H2 id="web">Using Contrast on the web</H2>
      <P className="mt-md">
        The React components on this site are faithful ports built on shadcn/ui and Radix, styled only with tokens generated from the Dart source. They are published as a shadcn registry, so any Next.js + Tailwind v4 project can add them:
      </P>
      <H3 id="registry">shadcn registry</H3>
      {ARTIFACT ? (
        <Callout title="The registry needs a real host">
          This preview is a self-contained copy of the site, so it does not serve the registry. Build the site (<C>REGISTRY_URL=https://&lt;host&gt; npm run build</C> in <C>site/</C>), serve <C>site/out</C> from that host, then run <C>npx shadcn@latest add https://&lt;host&gt;/r/contrast-theme.json</C> (or <C>…/r/contrast-button.json</C>, <C>…/r/contrast-all.json</C>).
        </Callout>
      ) : (
        <>
      <CodeBlock className="mt-sm" lang="sh" code={`# the theme: CSS variables for every role, the type scale, radii, space, motion
npx shadcn@latest add https://<this-site>/r/contrast-theme.json

# components (each pulls in the theme and the icon set)
npx shadcn@latest add https://<this-site>/r/contrast-button.json
npx shadcn@latest add https://<this-site>/r/contrast-segmented-control.json
npx shadcn@latest add https://<this-site>/r/contrast-all.json   # everything`} />
      <P className="mt-md text-text-secondary">
        Replace <C>&lt;this-site&gt;</C> with the host serving the static build. Items link to each other by absolute URL, so build with <C>REGISTRY_URL=https://&lt;this-site&gt; npm run build</C>; the registry is written by <C>npx shadcn@latest build</C> into <C>out/r/</C>.
      </P>
        </>
      )}
      <Pager href="/docs/getting-started" />
    </>
  );
}
