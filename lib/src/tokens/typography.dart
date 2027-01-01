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
  /// 1.4 — the least line height of display, headlines, titles and labels.
  static const double tight = 1.4;

  /// 1.5 — body text and captions you set yourself.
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
    TextStyle s(double size, double line, FontWeight w) => TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: w,
      height: line / size,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    );
    return ContrastTypography(
      displayLarge: s(57, 80, ContrastWeight.semibold),
      displayMedium: s(45, 64, ContrastWeight.semibold),
      displaySmall: s(36, 52, ContrastWeight.semibold),
      headlineLarge: s(32, 46, ContrastWeight.semibold),
      headlineMedium: s(28, 40, ContrastWeight.semibold),
      headlineSmall: s(24, 34, ContrastWeight.semibold),
      titleLarge: s(22, 32, ContrastWeight.semibold),
      titleMedium: s(16, 24, ContrastWeight.semibold),
      titleSmall: s(14, 20, ContrastWeight.semibold),
      bodyLarge: s(16, 24, ContrastWeight.regular),
      bodyMedium: s(14, 20, ContrastWeight.regular),
      bodySmall: s(12, 18, ContrastWeight.regular),
      labelLarge: s(14, 20, ContrastWeight.medium),
      labelMedium: s(12, 18, ContrastWeight.medium),
      labelSmall: s(11, 16, ContrastWeight.medium),
    );
  }

  /// The default scale in the system font.
  static final ContrastTypography standard = ContrastTypography.withFamily(
    null,
  );

  /// 57 / semibold — hero numbers, splash statements. Rare.
  final TextStyle displayLarge;

  /// 45 / semibold — large hero titles.
  final TextStyle displayMedium;

  /// 36 / semibold — onboarding and empty-state statements.
  final TextStyle displaySmall;

  /// 32 / semibold — top-level page titles on large screens.
  final TextStyle headlineLarge;

  /// 28 / semibold — page titles, confirmation titles.
  final TextStyle headlineMedium;

  /// 24 / semibold — dialog titles.
  final TextStyle headlineSmall;

  /// 22 / semibold — top bar titles, section headers, sheet titles.
  final TextStyle titleLarge;

  /// 16 / semibold — card titles, large button labels.
  final TextStyle titleMedium;

  /// 14 / semibold — group headers, add-on and small card titles.
  final TextStyle titleSmall;

  /// 16 / regular — default reading text, field values.
  final TextStyle bodyLarge;

  /// 14 / regular — supporting text, list subtitles.
  final TextStyle bodyMedium;

  /// 12 / regular — captions, row subtitles, helper and error text.
  final TextStyle bodySmall;

  /// 14 / medium — buttons, chips, segments, row titles.
  final TextStyle labelLarge;

  /// 12 / medium — tags, step labels, nav labels.
  final TextStyle labelMedium;

  /// 11 / medium — badge counts, chat times, overlines.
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
  /// One step heavier: regular text becomes semibold, anything heavier
  /// becomes bold. Use for emphasis and card titles, where other systems
  /// would use colour.
  TextStyle get emphasized => copyWith(
    fontWeight:
        (fontWeight ?? ContrastWeight.regular).value <=
            ContrastWeight.regular.value
        ? ContrastWeight.semibold
        : ContrastWeight.bold,
  );

  /// Tabular (fixed-width) figures, for prices, counts, timers and tables,
  /// so digits line up and do not jitter as they change.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
