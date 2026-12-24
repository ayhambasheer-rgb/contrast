# Contrast

A monotone baseline design system for Flutter mobile apps. Black, white and a neutral grey ramp — nothing else. Contrast gives any product a clean, accessible, right-to-left-ready starting point that it can extend without breaking.

- **Monotone by construction.** Hierarchy by weight and space; state by fill and stroke; status by icon and words. No hue anywhere.
- **Accessible.** Every text pair meets WCAG 2.2 AA (most exceed 7:1), every control boundary 3:1, every target 48dp, a 2dp focus ring with a 2dp gap, reduce-motion support. Checked by tests.
- **Multilingual.** Directional layouts that mirror in RTL, line heights ≥ 1.4 for tall scripts, bidi-safe number and currency formatting, 200% text scale tested.
- **Material 3 underneath.** `ContrastTheme.material()` returns a complete `ThemeData` with every component theme filled, so plain Material widgets look right too.
- **Light and dark** from the same semantic roles.
- **36 components**, 134 tokens, 320+ tests, a web gallery and comprehensive guidelines.

## Install

```yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: v1.0.0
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
    appBar: const ContrastTopBar(title: 'Home'),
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

Inside widgets: `context.colors.textSecondary`, `context.type.titleMedium`, `ContrastSpace.lg`, `ContrastRadius.mdAll`, `ContrastMotion.of(context, ContrastMotion.normal)`.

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
    foundations/       ContrastFormat, ContrastIcons, ContrastStatus,
                       ContrastTappable, ContrastFocusRing, ContrastFocusHost
    components/        buttons, inputs, selection, containers, labels,
                       feedback, navigation, data
test/                  theme, contrast ratios, tokens, foundations, every
                       component in LTR/RTL × text scale 1.0/2.0, a11y guidelines
example/               the gallery app (web): foundations, components,
                       patterns, guidelines; light/dark and LTR/RTL toggles
docs/
  GUIDELINES.md        principles, colour, type, layout, icons, every
                       component, patterns, accessibility, theming, versioning
  TOKENS.md            every token with its value (generated)
  COMPONENTS.md        inventory with API summary
  screenshots/         gallery screenshots
tool/
  generate_tokens_md.py  regenerates docs/TOKENS.md
SKILL.md               Claude Code skill for building UI with Contrast
```

## Gallery

```sh
cd example
flutter run -d chrome          # or: flutter build web
```

Query parameters for direct links: `?page=0..3` (Foundations, Components, Patterns, Guidelines), `&theme=dark`, `&dir=rtl`. The RTL toggle mirrors the layout and switches Material localisations to Arabic; sample copy stays English, so a translated product supplies its own strings. The guidelines page renders a bundled copy of `docs/GUIDELINES.md`; run `example/tool/sync_guidelines.sh` after editing it (a test fails if the copy drifts).

## Screenshots

In `docs/screenshots/`:

| | |
|---|---|
| `phone-light-components.png` | Components, light, LTR, 393×852 |
| `phone-dark-foundations.png` | Foundations (contrast ratios), dark, 393×852 |
| `phone-light-rtl-patterns.png` | Patterns, light, RTL, 393×852 |
| `phone-dark-rtl-patterns.png` | Patterns (settings, checkout), dark, RTL, 393×852 |
| `desktop-light-foundations.png` | Foundations, light, 1280×800 |
| `desktop-dark-components.png` | Components, dark, 1280×800 |
| `desktop-light-rtl-guidelines.png` | Guidelines, light, RTL, 1280×800 |

## Quality gates

```sh
flutter analyze            # strict lints, public API docs required
dart format --set-exit-if-changed lib test
flutter test               # package
cd example && flutter analyze && flutter test && flutter build web
```

## For AI coding agents

`SKILL.md` is a Claude Code skill (`contrast-design-system`): install by copying or symlinking this repository into `.claude/skills/contrast-design-system/` of a project, or reference it from the project’s CLAUDE.md.

## License

MIT — see [LICENSE](LICENSE).
