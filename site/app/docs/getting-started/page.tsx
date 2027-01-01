import type { Metadata } from "next";
import { C, Callout, H2, H3, P, PageHeader, Pager } from "@/components/docs/page";
import { CodeBlock } from "@/components/docs/code-block";
import { SITE, VERSION } from "@/lib/site";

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
      ref: v${VERSION}        # latest release; use main for unreleased changes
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
      <P className="mt-sm">In a new folder, make a project and set up shadcn. Skip this if you have one.</P>
      <CodeBlock className="mt-sm" lang="sh" code={`npx create-next-app@latest my-web --yes
cd my-web
npx shadcn@latest init --defaults`} />
      <P className="mt-md">Then add every component, or only the ones you need. Each brings the theme and the icons with it.</P>
      <CodeBlock className="mt-sm" lang="sh" code={`npx shadcn@latest add ${SITE}/r/contrast-all.json

npx shadcn@latest add ${SITE}/r/contrast-button.json
npx shadcn@latest add ${SITE}/r/contrast-segmented-control.json

# only the tokens: colours, type, space, radii, motion
npx shadcn@latest add ${SITE}/r/contrast-theme.json`} />
      <CodeBlock className="mt-md" lang="tsx" code={`import { Button } from "@/components/contrast/buttons";

<Button label="Pay now" onClick={pay} />`} />
      <P className="mt-md text-text-secondary">
        The theme sets the page background, the text colour and the system font. To use your own font, change <C>--font-sans</C> in <C>globals.css</C> after adding it. Add <C>class=&quot;dark&quot;</C> to <C>&lt;html&gt;</C> for the dark theme. For Arabic, wrap the app in <C>{`<ContrastScope dir="rtl" words={arabicWords}>`}</C>, so what screen readers say is Arabic too. Fields and quiet buttons have a hairline edge; for a 3:1 edge, set <C>--border-control</C> to <C>var(--border-strong)</C>.
      </P>
      <Pager href="/docs/getting-started" />
    </>
  );
}
