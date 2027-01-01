# Theming, brand accents and extending Contrast

How to give a product its identity without breaking the monotone system, and how to extend Contrast when a pattern is missing.

The quickest way is Contrast Studio: `/contrast:studio` opens a wizard that reads a brand from a logo or a website, previews it and writes all of this (`lib/design_system/brand.dart`). The rules below are what it follows.

## Adding a brand accent safely

Identity comes from a font (`withFamily`), neutral role tweaks (`ContrastColors.light.copyWith(canvas: …)`, then run the contrast tests) and — only if needed — an accent in your own `ThemeExtension` for brand moments: logo, illustration, a marketing hero. Selection, focus, status and disabled stay on Contrast roles. If an accent must touch an interactive element, check 4.5:1 (text) or 3:1 (shapes) on both canvases. Full rules: [GUIDELINES.md › Theming & extending](GUIDELINES.md#theming--extending).

<!-- snippet: brand -->
```dart
@immutable
class BrandAccent extends ThemeExtension<BrandAccent> {
  const BrandAccent({required this.accent});

  final Color accent;

  @override
  BrandAccent copyWith({Color? accent}) => BrandAccent(accent: accent ?? this.accent);

  @override
  BrandAccent lerp(covariant BrandAccent? other, double t) =>
      BrandAccent(accent: Color.lerp(accent, other?.accent, t)!);
}

// `extensions:` replaces the list, so keep the ContrastTheme in it.
final brandedTheme = ContrastTheme.material(ContrastTheme.light).copyWith(
  extensions: [
    ContrastTheme.light,
    // contrast-ignore: hue-color — a brand moment, never state or status.
    const BrandAccent(accent: Color(0xFF0057FF)),
  ],
);

// Brand moments only (logo, illustration, one hero) — never state or status.
Widget brandMark(BuildContext context) => ContrastIcon(
  ContrastIcons.palette,
  size: ContrastSize.iconLg,
  color: Theme.of(context).extension<BrandAccent>()?.accent,
);
```

## Extending Contrast

- **In a product:** change the font (`ContrastTypography.withFamily`), adjust neutral roles (`ContrastColors.copyWith`, then re-check contrast), add brand moments through your own `ThemeExtension` (above). Don’t introduce new spacing, radius or type values — propose a token.
- **Missing pattern:** compose existing components first; if you must build a widget, read tokens from `context.colors`/`context.type`, use `ContrastTappable` for interaction, pills for controls and `ContrastRadius` containers, and test it in LTR/RTL at 1× and 2× in both themes.
- **In this repository:** a new component needs API docs (purpose, use for, don’t use for, tokens), tests in LTR/RTL at text scale 1 and 2, a gallery entry, and updates to CHANGELOG, COMPONENTS, GUIDELINES and TOKENS (`python3 tool/generate_tokens_md.py`). Changing a code block in this skill means editing `test/skill_recipes_test.dart`, then `dart format test && python3 tool/sync_skill_snippets.py && flutter test`.
