// Written by Contrast Studio from design/brand.json. Change the brand there or
// with /contrast:studio, then run `dart run contrast:studio generate`.
// contrast-ignore-file: hue-color, raw-color — this file defines the brand.
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// Nour's $hop on Contrast: the themes, the brand colour and the logo.
abstract final class Brand {
  /// The product name.
  static const String name = 'Nour\'s \$hop';

  static final ContrastTypography _typography = ContrastTypography.withFamily(
    'Inter',
    fallback: const ['Cairo'],
  );

  /// Contrast in this brand, light.
  static final ContrastTheme light = ContrastTheme.light.copyWith(
    typography: _typography,
    colors: ContrastColors.light.copyWith(
      canvas: const Color(0xFFF7F5F1),
      surfaceSunken: const Color(0xFFF7F5F1),
      surfaceMuted: const Color(0xFFF7F5F1),
      surfaceHover: const Color(0xFFE4E2DE),
      surfaceSelected: const Color(0xFFEDEBE7),
      borderSubtle: const Color(0xFFE4E2DE),
      borderDisabled: const Color(0xFFD4D2CE),
      actionDisabled: const Color(0xFFE4E2DE),
      skeleton: const Color(0xFFEDEBE7),
      action: const Color(0xFFCA7B39),
      onAction: const Color(0xFF000000),
    ),
  );

  /// Contrast in this brand, dark.
  static final ContrastTheme dark = ContrastTheme.dark.copyWith(
    typography: _typography,
    colors: ContrastColors.dark.copyWith(
      surface: const Color(0xFF1B1A17),
      surfaceMuted: const Color(0xFF272623),
      surfaceHover: const Color(0xFF42403D),
      surfaceSelected: const Color(0xFF272623),
      borderSubtle: const Color(0xFF272623),
      borderDisabled: const Color(0xFF42403D),
      actionDisabled: const Color(0xFF272623),
      skeleton: const Color(0xFF272623),
      action: const Color(0xFFF4A261),
    ),
  );

  /// For `MaterialApp.theme`.
  static final ThemeData lightTheme = _material(
    light,
    const BrandAccent(accent: Color(0xFFF4A261), onAccent: Color(0xFF000000)),
  );

  /// For `MaterialApp.darkTheme`.
  static final ThemeData darkTheme = _material(
    dark,
    const BrandAccent(accent: Color(0xFFF4A261), onAccent: Color(0xFF000000)),
  );

  static ThemeData _material(ContrastTheme theme, BrandAccent accent) =>
      ContrastTheme.material(theme).copyWith(extensions: [theme, accent]);
}

/// The brand colour, for brand moments: the logo, an illustration, one hero.
/// It is also the main button (ContrastColors.action). Never use it for status or selection.
@immutable
class BrandAccent extends ThemeExtension<BrandAccent> {
  /// A brand colour and what is written on it.
  const BrandAccent({required this.accent, required this.onAccent});

  /// The brand colour of this theme.
  final Color accent;

  /// Text and icons on [accent]; at least 4.5:1.
  final Color onAccent;

  /// The brand colour of the nearest theme.
  static BrandAccent of(BuildContext context) =>
      Theme.of(context).extension<BrandAccent>()!;

  @override
  BrandAccent copyWith({Color? accent, Color? onAccent}) => BrandAccent(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
  );

  @override
  BrandAccent lerp(covariant BrandAccent? other, double t) => BrandAccent(
    accent: Color.lerp(accent, other?.accent, t)!,
    onAccent: Color.lerp(onAccent, other?.onAccent, t)!,
  );
}

/// The logo, right for the theme it is on.
class BrandLogo extends StatelessWidget {
  /// The logo, [height] tall.
  const BrandLogo({
    super.key,
    this.height = ContrastSize.iconMd,
    this.semanticLabel = Brand.name,
  });

  /// How tall it is.
  final double height;

  /// What screen readers say.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    // No logo yet: the name stands in for it.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(semanticLabel, style: context.type.titleLarge.emphasized),
    );
  }
}
