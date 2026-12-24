// contrast-ignore-file: raw-font — this file defines the type scale.
import 'package:flutter/widgets.dart';

/// Font weights Contrast uses. Hierarchy in a monotone system leans on
/// weight, so keep to these four.
abstract final class ContrastWeight {
  /// 400 — body text.
  static const FontWeight regular = FontWeight.w400;

  /// 500 — emphasised body, field values.
  static const FontWeight medium = FontWeight.w500;

  /// 600 — titles, labels, buttons.
  static const FontWeight semibold = FontWeight.w600;

  /// 700 — display and headlines, selected and error emphasis.
  static const FontWeight bold = FontWeight.w700;
}

/// Line-height multipliers. Every style is at least 1.4 so Arabic, Thai,
/// Devanagari and other scripts with tall ascenders and descenders never
/// clip, and wrapped lines stay readable at 200% text scale.
abstract final class ContrastLeading {
  /// 1.4 — display, headlines, titles and labels.
  static const double tight = 1.4;

  /// 1.5 — body text and captions.
  static const double body = 1.5;
}

/// The Contrast type scale: the 15 Material 3 roles, retuned for a
/// monotone system (heavier titles, generous leading).
///
/// The family is the platform system font by default (`fontFamily: null`):
/// San Francisco on iOS, Roboto on Android, Segoe on Windows. Use
/// [ContrastTypography.withFamily] to set a product font; the scale, weights
/// and leading are kept.
///
/// Use for: every text style, via `context.type.bodyLarge`. Don't use for:
/// one-off sizes. If a size is missing, the design needs a different role.
@immutable
class ContrastTypography {
  /// A full scale. Prefer [standard], [withFamily] and [copyWith].
  const ContrastTypography({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  /// The scale in the given [family] (null: the system font), with optional
  /// [fallback] families for scripts the primary font lacks.
  factory ContrastTypography.withFamily(
    String? family, {
    List<String>? fallback,
  }) {
    TextStyle s(double size, FontWeight w, double h, [double ls = 0]) =>
        TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: w,
          height: h,
          letterSpacing: ls,
          leadingDistribution: TextLeadingDistribution.even,
        );
    const t = ContrastLeading.tight;
    const b = ContrastLeading.body;
    return ContrastTypography(
      displayLarge: s(48, ContrastWeight.bold, t, -0.5),
      displayMedium: s(40, ContrastWeight.bold, t, -0.25),
      displaySmall: s(34, ContrastWeight.bold, t),
      headlineLarge: s(30, ContrastWeight.bold, t),
      headlineMedium: s(26, ContrastWeight.bold, t),
      headlineSmall: s(22, ContrastWeight.bold, t),
      titleLarge: s(20, ContrastWeight.semibold, t),
      titleMedium: s(17, ContrastWeight.semibold, t),
      titleSmall: s(15, ContrastWeight.semibold, t),
      bodyLarge: s(16, ContrastWeight.regular, b),
      bodyMedium: s(14, ContrastWeight.regular, b),
      bodySmall: s(13, ContrastWeight.regular, b),
      labelLarge: s(15, ContrastWeight.semibold, t),
      labelMedium: s(13, ContrastWeight.semibold, t),
      labelSmall: s(12, ContrastWeight.semibold, t, 0.2),
    );
  }

  /// The default scale in the system font.
  static final ContrastTypography standard = ContrastTypography.withFamily(
    null,
  );

  /// 48 / bold — hero numbers, splash statements. Rare.
  final TextStyle displayLarge;

  /// 40 / bold — large hero titles.
  final TextStyle displayMedium;

  /// 34 / bold — onboarding and empty-state statements.
  final TextStyle displaySmall;

  /// 30 / bold — top-level page titles on large screens.
  final TextStyle headlineLarge;

  /// 26 / bold — page titles.
  final TextStyle headlineMedium;

  /// 22 / bold — section titles, dialog titles.
  final TextStyle headlineSmall;

  /// 20 / semibold — top bar titles, card titles.
  final TextStyle titleLarge;

  /// 17 / semibold — list titles, sheet titles.
  final TextStyle titleMedium;

  /// 15 / semibold — group headers, small card titles.
  final TextStyle titleSmall;

  /// 16 / regular — default reading text, field values.
  final TextStyle bodyLarge;

  /// 14 / regular — supporting text, list subtitles.
  final TextStyle bodyMedium;

  /// 13 / regular — captions, helper and error text, metadata.
  final TextStyle bodySmall;

  /// 15 / semibold — buttons, tabs.
  final TextStyle labelLarge;

  /// 13 / semibold — chips, tags, segmented controls, nav labels.
  final TextStyle labelMedium;

  /// 12 / semibold — badges, overlines, table headers.
  final TextStyle labelSmall;

  /// Every style by its role name, largest first.
  Map<String, TextStyle> get all => {
    'displayLarge': displayLarge,
    'displayMedium': displayMedium,
    'displaySmall': displaySmall,
    'headlineLarge': headlineLarge,
    'headlineMedium': headlineMedium,
    'headlineSmall': headlineSmall,
    'titleLarge': titleLarge,
    'titleMedium': titleMedium,
    'titleSmall': titleSmall,
    'bodyLarge': bodyLarge,
    'bodyMedium': bodyMedium,
    'bodySmall': bodySmall,
    'labelLarge': labelLarge,
    'labelMedium': labelMedium,
    'labelSmall': labelSmall,
  };

  /// A copy with the given styles replaced.
  ContrastTypography copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
  }) => ContrastTypography(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
  );

  @override
  bool operator ==(Object other) {
    if (other is! ContrastTypography) return false;
    final a = all.values.toList();
    final b = other.all.values.toList();
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(all.values);
}

/// Weight helpers for emphasis without colour.
extension ContrastEmphasis on TextStyle {
  /// One weight step heavier (400 → 500 → 600 → 700). Use for emphasis,
  /// selected labels and error text, where other systems would use colour.
  TextStyle get emphasized {
    final w = fontWeight ?? ContrastWeight.regular;
    final next = w.value >= 600
        ? ContrastWeight.bold
        : w.value >= 500
        ? ContrastWeight.semibold
        : ContrastWeight.medium;
    return copyWith(fontWeight: next);
  }

  /// Tabular (fixed-width) figures, for prices, counts, timers and tables,
  /// so digits line up and do not jitter as they change.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
