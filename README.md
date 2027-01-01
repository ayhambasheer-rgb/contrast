<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/logo-white.svg">
    <img src="docs/brand/logo.svg" alt="Contrast" height="48">
  </picture>
</h1>

A monotone baseline design system for Flutter mobile apps. Black, white and a neutral grey ramp — nothing else. Contrast gives any product a clean, accessible, right-to-left-ready starting point that it can extend without breaking.

## Use with Claude Code

Contrast ships as a **Claude Code plugin** — a workbench that teaches Claude the system, checks every Dart file it writes, and generates screens that already follow the rules. Install it inside Claude Code with two commands:

```text
/plugin marketplace add ayhambasheer-rgb/contrast
/plugin install contrast@contrast
```

(Or in one step: `/plugin install contrast --marketplace ayhambasheer-rgb/contrast`. From a shell: `claude plugin marketplace add ayhambasheer-rgb/contrast && claude plugin install contrast@contrast`.) Run `/reload-plugins` if Claude Code asks. Private fork? The same commands work with your fork's `owner/repo` once `git clone` of it works on your machine (SSH key or a credential helper such as `gh auth setup-git`).

### What you get

| Part | What it does |
|---|---|
| **Skill** `contrast-design-system` | Loads automatically for Flutter UI work. A lean core (rules, a picker for all 88 components, token cheat sheet, checklist) plus references Claude opens only when needed: 13 screen templates, 14 recipes (states, segmented control, filters sheet, reviews, tickets, confirm/undo …), Arabic/RTL, theming, anti-patterns, troubleshooting, and the full GUIDELINES, TOKENS and COMPONENTS docs. Every code block compiles and is tested. |
| **Guardrail hook** | After every `Write`/`Edit` of a `.dart` file in an app that depends on Contrast, runs `contrast:check` on it (~0.1 s) and feeds violations — Material icons, hues, raw spacing/radii/fonts, left/right, unlabelled tap targets, fixed heights around text, a second primary button … — back to Claude with the fix, so they are corrected before you see them. |
| **Contrast Studio** | `/contrast:studio` opens a wizard on your computer: it reads your brand from a logo or a website, shows the system in it, and generates it on a GitHub test branch. [More](#contrast-studio) |
| **Commands** | `/contrast:setup` (dependency, themes, Arabic/RTL locales, island shell) · `/contrast:screen <type> <Name>` (home, list, detail, form, settings, checkout, sign-in, onboarding, search, profile, chat, empty — with all states and a test) · `/contrast:component <Name>` · `/contrast:audit [path]` · `/contrast:fix [path]` · `/contrast:states <screen>` · `/contrast:rtl [path]` |
| **Reviewer agent** `contrast-ui-reviewer` | A read-only UI/UX reviewer for what a linter cannot see: hierarchy, one primary action, loading/empty/error/offline states, copy and tone, accessibility, RTL, 48dp targets, text scaling, destructive safety, navigation. Returns `file:line` findings with fixes, prioritised P0–P2. |
| **Starter app** | `plugin/templates/starter_app`: a three-tab island app (Home, Orders with every state, Account) in light/dark and English/Arabic, with a widget test. |

### 60-second quick start

1. In an empty folder (or an existing Flutter app), start `claude` and run `/contrast:setup`. It adds the dependency, wraps `MaterialApp` in the Contrast themes with Arabic/RTL locales, sets up the island shell and runs the checker.
2. `/contrast:screen list Orders` — a searchable list with skeleton, empty, error and offline states and a widget test that pumps it in LTR/RTL at 200% text.
3. Ask for features in plain words (“add a checkout with a promo code”); the skill picks the components and the hook keeps the code on-system.
4. `/contrast:audit` before you ship.

### Update, disable, uninstall

- **Update:** `/plugin` → *Marketplaces* → `contrast` → *Update marketplace* (or turn on auto-update there); from a shell `claude plugin update contrast@contrast`. Then `/reload-plugins`.
- **Turn off just the hook:** set `CONTRAST_HOOK=off` in the environment (e.g. `"env": { "CONTRAST_HOOK": "off" }` in `.claude/settings.json`); `CONTRAST_HOOK=errors` reports errors only. To pause all hooks, `"disableAllHooks": true`.
- **Disable / uninstall:** `/plugin disable contrast@contrast` / `/plugin uninstall contrast@contrast`, or `claude plugin uninstall contrast@contrast`; remove the marketplace with `/plugin marketplace remove contrast`.

### Guardrails in CI

The checker is a plain Dart CLI in the package, so it runs anywhere the package is a dependency:

```sh
dart run contrast:check lib              # exit 1 on errors
dart run contrast:check --json lib       # machine-readable
dart run contrast:check --list-rules     # the 19 rules
```

Add it after `flutter analyze` in your pipeline, for example in GitHub Actions:

```yaml
- run: flutter pub get
- run: flutter analyze
- run: dart run contrast:check lib
- run: flutter test
```

This repository runs the same gates on itself in [`.github/workflows/contrast-check.yml`](.github/workflows/contrast-check.yml). Suppress a finding only with a reason: `// contrast-ignore: rule-id — why` (line) or `// contrast-ignore-file: rule-id — why` (file).

### Without Claude Code

The skill is plain Markdown: copy `plugin/skills/contrast-design-system/` into `.claude/skills/` (or any agent's skills folder), and use the checker directly.

## Highlights


- **Monotone by construction.** Hierarchy by weight and space; a choice by a 1.5dp outline; status by icon and words. Solid black is left to the one primary action and to where you are. No hue anywhere.
- **Accessible.** Every text pair meets WCAG 2.2 AA (most exceed 7:1), every stroke that identifies a control 3:1, every target 48dp (page dots 24), a 2dp focus ring with a 2dp gap, reduce-motion support. Checked by tests.
- **Multilingual.** Directional layouts that mirror in RTL, line heights ≥ 1.4 for tall scripts, bidi-safe number and currency formatting, 200% text scale tested.
- **Material 3 underneath.** `ContrastTheme.material()` returns a complete `ThemeData` with every component theme filled, so plain Material widgets look right too.
- **Pills for controls, rounded rectangles for containers.** Buttons, chips, segmented controls, tabs, search, steppers, tags and navigation indicators are pills; cards (20), fields and options (12), dialogs and sheets (28) keep finite radii. A button rounds off while it is pressed. Focus rings follow the shape.
- **Hugeicons.** Stroke-rounded icons named by meaning (`ContrastIcons`), drawn with `ContrastIcon`: token sizes, one stroke weight, RTL mirroring. No Material glyphs.
- **Whole screens, not only parts:** list and detail page templates, a frosted island that slides to the current tab, a floating action bar, sheet headers, and reviews, tickets, messaging and checkout components for real products.
- **Light and dark** from the same semantic roles: a grey canvas with white cards in light, black with grey-900 surfaces in dark.
- **88 components**, 220 tokens, 1,117 package tests, a web gallery, comprehensive guidelines, a guardrail checker (`dart run contrast:check`) and a Claude Code plugin whose every snippet is compile-checked.

## Install

```yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: v2.1.0        # latest release; use main for unreleased changes
  flutter_localizations:
    sdk: flutter
```

Requires Flutter ≥ 3.35 (for `RadioGroup`) / Dart ≥ 3.8. Built and tested on Flutter 3.50. Pin `ref:` to a tag or commit for reproducible builds. Starting a new app? Copy [`plugin/templates/starter_app`](plugin/templates/starter_app) (see its README) or run `/contrast:setup`.

## Quick start

```dart
import 'package:contrast/contrast.dart';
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
}
```

Inside widgets: `context.colors.textSecondary`, `context.type.titleMedium`, `ContrastSpace.lg`, `ContrastRadius.cardAll`, `ContrastShape.pill`, `ContrastIcon(ContrastIcons.search)`, `ContrastMotion.of(context, ContrastMotion.normal)`.

Icons: always `ContrastIcon(ContrastIcons.x)` (or pass `ContrastIcons.x` to a component's `icon:`). Never `Icon(Icons.x)`; for a glyph not in the set, use `ContrastIcon(HugeIcons.strokeRoundedX)` and promote it to `ContrastIcons` once it is used twice.

## Theming

Change roles and type, never components:

```dart
final theme = ContrastTheme.light.copyWith(
  typography: ContrastTypography.withFamily('Inter', fallback: ['Noto Sans Arabic']),
  colors: ContrastColors.light.copyWith(canvas: const Color(0xFFF7F7F7)),
);
MaterialApp(theme: ContrastTheme.material(theme));
```

Adding a brand accent? Put it in your own `ThemeExtension` and use it only for brand moments; keep selection, focus, status and disabled on Contrast roles. See [docs/GUIDELINES.md › Theming & extending](docs/GUIDELINES.md#theming--extending).

## Structure

```
lib/
  contrast.dart        everything
  tokens.dart          tokens only
  theme.dart           theme + tokens
  foundations.dart     format, icons, status, tappable/focus primitives
  src/
    tokens/            colors, typography, spacing, radius, stroke, size,
                       elevation, motion, opacity
    theme/             ContrastTheme (ThemeExtension) + Material 3 ThemeData
    foundations/       ContrastFormat, ContrastIcons + ContrastIcon
                       (Hugeicons), ContrastStatus, ContrastSurfaceScope,
                       ContrastTappable, ContrastFocusRing, ContrastFocusHost
    components/        buttons, inputs, selection, containers, labels,
                       feedback, navigation, carousel, data, reviews,
                       tickets, messaging, content
test/                  theme, contrast ratios, tokens, foundations, every
                       component in LTR/RTL × text scale 1.0/2.0, a11y guidelines,
                       every skill snippet (skill_recipes_test.dart), the
                       checker rules (check_test.dart, fixtures/)
bin/check.dart         the guardrail checker CLI (dart run contrast:check)
example/               the gallery app (web): foundations, components,
                       patterns, guidelines; light/dark and LTR/RTL toggles
docs/
  GUIDELINES.md        principles, colour, type, layout, icons, every
                       component, patterns, accessibility, theming, versioning
  TOKENS.md            every token with its value (generated)
  COMPONENTS.md        inventory with API summary
  brand/               the logo and the mark, black and white (SVG)
  screenshots/         gallery screenshots
tool/
  generate_tokens_md.py    regenerates docs/TOKENS.md
  sync_skill_snippets.py   copies the checked snippets and docs into the skill
.claude-plugin/
  marketplace.json     the `contrast` marketplace (one plugin: ./plugin)
plugin/                the Claude Code plugin
  .claude-plugin/plugin.json
  skills/
    contrast-design-system/  SKILL.md (core) + references/ (templates,
                             recipes, rtl-arabic, theming, anti-patterns,
                             troubleshooting, GUIDELINES, TOKENS, COMPONENTS)
    studio/ setup/ screen/ component/ audit/ fix/ states/ rtl/   the /contrast:* commands
  agents/contrast-ui-reviewer.md
  hooks/hooks.json, contrast-check.sh   PostToolUse guardrail
  templates/starter_app/   minimal app on Contrast
SKILL.md               pointer to the plugin skill (kept for old links)
```

## Gallery

```sh
cd example
flutter run -d chrome          # or: flutter build web
```

Query parameters for direct links: `?page=0..3` (Foundations, Components, Patterns, Guidelines), `&theme=dark`, `&dir=rtl`. The RTL toggle mirrors the layout and switches Material localisations to Arabic; sample copy stays English, so a translated product supplies its own strings. The guidelines page renders a bundled copy of `docs/GUIDELINES.md`; run `example/tool/sync_guidelines.sh` after editing it (a test fails if the copy drifts).

## Website

`site/` is the documentation and preview website: a Next.js + Tailwind + [shadcn/ui](https://ui.shadcn.com) app with React ports of all 88 components, live previews of every variant and state (with Flutter snippets), the foundations (colour roles with live contrast ratios, type, space, radius, elevation, stroke, motion, icons), 12 full-screen patterns in phone frames, the guidelines, and the real Flutter gallery embedded from `site/public/flutter/`.

```sh
cd site
npm install
npm run dev            # http://localhost:3000
npm run build          # static export to site/out (regenerates tokens, icons, API tables, registry)
cd out && python3 -m http.server 8080   # any plain static server, at the root path
npm run build:artifact # single-page artifact build to site/out-artifact (hash routes, relative paths)
npm run check          # no-hue check, ESLint, TypeScript
npm run flutter        # rebuild the embedded Flutter gallery (needs Flutter)
```

The build is a fully static site (`output: 'export'`): every page is prerendered, theme/direction and search run client-side, and nothing is fetched from external hosts at runtime (system fonts, Hugeicons from npm, the Flutter gallery loads its own CanvasKit from `/flutter/canvaskit/`).

`npm run build:artifact` builds the same pages and components with Vite (`site/vite.config.mts`, entry `site/artifact/main.tsx`) into one `index.html` + `app.js` + `app.css` and a copy of the Flutter gallery: hash routes (`#components-button`, `#patterns-checkout`), only relative paths, no inline scripts, so it runs from any subpath or a sandboxed iframe.

Tokens are generated from `lib/src/tokens/*.dart` (`site/scripts/tokens.mjs` → `site/app/contrast-tokens.css`), icons from `lib/src/foundations/icons.dart`, and the props tables from the Dart constructors (`site/scripts/api.mjs`), so the site cannot drift from the package. The components are also a shadcn registry (`site/registry.json`, built into `site/out/r/*.json`). To use them in a web project set up with shadcn: `npx shadcn@latest add https://contrast-design-system.vercel.app/r/contrast-all.json` (or `…/r/contrast-button.json`, `…/r/contrast-theme.json`). Registry items link to each other by absolute URL: Vercel builds use their own address, and another host needs `REGISTRY_URL=https://<host> npm run build`.

## Contrast Studio

See the design system in your own brand, and generate it.

![The Contrast Studio wizard: a brand colour on the left, the system in that brand on two phones, light and dark](docs/screenshots/studio.png)

In Claude Code, with the plugin installed, run:

```text
/contrast:studio
```

1. A wizard opens in your browser. It runs on your computer, and its server answers only to that page.
2. Give it a logo, your website or your existing project. It finds the colours, the font and the name.
3. Choose, and watch the system change in light, dark and right-to-left.
4. Press **Generate with Claude**. Claude writes the themes, logo, fonts, tokens, a preview app and tests, creates or uses your GitHub project, and opens a draft pull request from a test branch. Your main branch is not touched.

Without Claude Code, run `dart run contrast:studio` in a Flutter project, then `dart run contrast:studio generate`.

The brand lives in `design/brand.json`. Your colour stays exact; where it would be hard to read, only the button moves, and you are told. Status, selection and focus stay black and white. The Studio uses the network for two things: reading the website you name, and Google Fonts.

## Screenshots

In `docs/screenshots/` (phone 393×852, desktop 1280×800, captured from the web gallery):

| | |
|---|---|
| `phone-light-components.png` | Buttons (pills), icon buttons, the island — light, LTR |
| `phone-light-segmented.png` | Segmented control, stepper, sliders — light |
| `phone-light-fields.png` | Fields with floating labels, error and disabled states — light |
| `phone-light-navigation.png` | Tabs, top bar forms, island and docked navigation — light |
| `phone-light-carousel-reviews.png` | Carousel, rating summary, review, rating input — light |
| `phone-light-tickets.png` | Rating input, ticket, passes — light |
| `phone-light-messaging-checkout.png` | Chat, quick replies, composer, result header — light |
| `phone-dark-components.png` | Buttons and the island — dark |
| `phone-dark-tickets.png` | Tickets and passes — dark |
| `phone-light-rtl-components.png` | Buttons and the island — light, RTL |
| `phone-dark-rtl-navigation.png` | Top bars and navigation — dark, RTL |
| `phone-light-foundations-icons.png` | The Hugeicons set — light |
| `phone-dark-foundations.png` | Foundations — dark |
| `phone-light-rtl-patterns.png` | Patterns — light, RTL |
| `desktop-light-foundations.png` | Foundations with the rail — light |
| `desktop-dark-components.png` | Components — dark |
| `desktop-light-rtl-guidelines.png` | Guidelines — light, RTL |

## Quality gates

```sh
flutter analyze            # strict lints, public API docs required
dart format --set-exit-if-changed lib test bin
flutter test               # package, skill snippets, checker
dart run contrast:check lib example/lib    # design-system guardrails
claude plugin validate .   # marketplace + plugin manifests
cd example && flutter analyze && flutter test && flutter build web
```

The starter app is checked with a local override: `cd plugin/templates/starter_app`, write `pubspec_overrides.yaml` with `dependency_overrides: {contrast: {path: ../../..}}`, then `flutter analyze && flutter test`. CI does all of this in [`.github/workflows/contrast-check.yml`](.github/workflows/contrast-check.yml).

## For AI coding agents

Use the Claude Code plugin ([Use with Claude Code](#use-with-claude-code)). The skill lives in [`plugin/skills/contrast-design-system/`](plugin/skills/contrast-design-system/SKILL.md); the root [`SKILL.md`](SKILL.md) only points there. Every ```dart block in the skill compiles, passes the checker and is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart`, which also fails if the Markdown drifts from the test or the copied docs drift from `docs/`.

Editing a snippet: change it in `test/skill_recipes_test.dart`, then `dart format test && python3 tool/sync_skill_snippets.py && flutter test`. After editing `docs/GUIDELINES.md`, `TOKENS.md` or `COMPONENTS.md`, run the same script to refresh the skill's copies.

## License

MIT — see [LICENSE](LICENSE).
