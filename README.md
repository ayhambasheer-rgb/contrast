# Contrast

A monotone baseline design system for Flutter mobile apps. Black, white and a neutral grey ramp — nothing else. Contrast gives any product a clean, accessible, right-to-left-ready starting point that it can extend without breaking.

- **Monotone by construction.** Hierarchy by weight and space; state by fill and stroke; status by icon and words. No hue anywhere.
- **Accessible.** Every text pair meets WCAG 2.2 AA (most exceed 7:1), every control boundary 3:1, every target 48dp, a 2dp focus ring with a 2dp gap, reduce-motion support. Checked by tests.
- **Multilingual.** Directional layouts that mirror in RTL, line heights ≥ 1.4 for tall scripts, bidi-safe number and currency formatting, 200% text scale tested.
- **Material 3 underneath.** `ContrastTheme.material()` returns a complete `ThemeData` with every component theme filled, so plain Material widgets look right too.
- **Pills for controls, rounded rectangles for containers.** Buttons, chips, segmented controls, tabs, search, steppers, tags and navigation indicators are pills; cards (20), fields (12), dialogs and sheets (28) keep finite radii. Focus rings follow the shape.
- **Hugeicons.** Stroke-rounded icons named by meaning (`ContrastIcons`), drawn with `ContrastIcon`: token sizes, one stroke weight, RTL mirroring. No Material glyphs.
- **Floating island navigation, Safeer-style headers and a hero carousel** out of the box; reviews, tickets and passes, messaging and checkout components for real products.
- **Light and dark** from the same semantic roles: a grey canvas with white cards in light, black with grey-900 surfaces in dark.
- **64 components**, 172 tokens, 786 tests, a web gallery, comprehensive guidelines and a Claude Code skill whose every snippet is compile-checked.

## Install

```yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: main          # pin a commit hash for reproducible builds
  flutter_localizations:
    sdk: flutter
```

Requires Flutter ≥ 3.35 (for `RadioGroup`) / Dart ≥ 3.8. Built and tested on Flutter 3.50.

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
  colors: ContrastColors.light.copyWith(canvas: const Color(0xFFFAFAFA)),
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
                       every SKILL.md snippet (skill_recipes_test.dart)
example/               the gallery app (web): foundations, components,
                       patterns, guidelines; light/dark and LTR/RTL toggles
docs/
  GUIDELINES.md        principles, colour, type, layout, icons, every
                       component, patterns, accessibility, theming, versioning
  TOKENS.md            every token with its value (generated)
  COMPONENTS.md        inventory with API summary
  screenshots/         gallery screenshots
tool/
  generate_tokens_md.py    regenerates docs/TOKENS.md
  sync_skill_snippets.py   copies the checked snippets into SKILL.md
SKILL.md               Claude Code skill for building UI with Contrast
```

## Gallery

```sh
cd example
flutter run -d chrome          # or: flutter build web
```

Query parameters for direct links: `?page=0..3` (Foundations, Components, Patterns, Guidelines), `&theme=dark`, `&dir=rtl`. The RTL toggle mirrors the layout and switches Material localisations to Arabic; sample copy stays English, so a translated product supplies its own strings. The guidelines page renders a bundled copy of `docs/GUIDELINES.md`; run `example/tool/sync_guidelines.sh` after editing it (a test fails if the copy drifts).

## Screenshots

In `docs/screenshots/` (phone 393×852, desktop 1280×800, captured from the web gallery):

| | |
|---|---|
| `phone-light-components.png` | Buttons (pills), icon buttons, the island — light, LTR |
| `phone-light-segmented.png` | Segmented control, stepper, slider, card — light |
| `phone-light-fields.png` | Filled fields, search pill, checkbox — light |
| `phone-light-navigation.png` | Tabs, top bar forms, island and docked navigation — light |
| `phone-light-carousel-reviews.png` | Carousel, rating summary, review, rating input — light |
| `phone-light-tickets.png` | Ticket, passes, voucher — light |
| `phone-light-messaging-checkout.png` | Chat, result header, key-value card, timeline — light |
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
dart format --set-exit-if-changed lib test
flutter test               # package
cd example && flutter analyze && flutter test && flutter build web
```

## For AI coding agents

[`SKILL.md`](SKILL.md) is a Claude Code skill (`contrast-design-system`): rules, a component picker for all 64 components, a token cheat sheet, twelve screen templates, recipes, Arabic/RTL guidance, anti-patterns and troubleshooting. Every code block in it compiles and is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart`, which also fails if the file drifts from the test.

Install it in another project (it links to the docs by absolute GitHub URL, so the file works on its own):

```sh
mkdir -p .claude/skills/contrast-design-system
# The repository is private: use the GitHub CLI (signed in) to fetch the file.
gh api repos/ayhambasheer-rgb/contrast/contents/SKILL.md \
  -H 'Accept: application/vnd.github.raw' \
  > .claude/skills/contrast-design-system/SKILL.md
```

Use `~/.claude/skills/contrast-design-system/SKILL.md` to make it available in all your projects. For offline use, copy `docs/GUIDELINES.md`, `TOKENS.md` and `COMPONENTS.md` into a `references/` folder next to it and point its three doc links there.

Editing a snippet: change it in `test/skill_recipes_test.dart`, then `dart format test && python3 tool/sync_skill_snippets.py && flutter test`.

## License

MIT — see [LICENSE](LICENSE).
