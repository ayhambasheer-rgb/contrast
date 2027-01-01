import 'package:flutter/widgets.dart';

/// Spacing on a 4/8 grid. Every padding, gap and margin is one of these.
///
/// Use for: insets, gaps between elements, page margins. Don't use for:
/// sizes of controls (see [ContrastSize]) or radii (see [ContrastRadius]).
/// Prefer [EdgeInsetsDirectional] so layouts mirror in right-to-left.
abstract final class ContrastSpace {
  /// 0 — flush.
  static const double none = 0;

  /// 2 — hairline nudges only (icon optical alignment). Off-grid; rare.
  static const double xxs = 2;

  /// 4 — between an icon and its label inside a dense control.
  static const double xs = 4;

  /// 8 — between related items: icon and text, chips in a row.
  static const double sm = 8;

  /// 12 — inside compact containers: chip and tag padding, list gaps.
  static const double md = 12;

  /// 16 — the default: page margin on phones, card padding, field padding.
  static const double lg = 16;

  /// 20 — between [lg] and [xl]: the padding of a roomy panel.
  static const double lgPlus = 20;

  /// 24 — between groups, dialog padding.
  static const double xl = 24;

  /// 32 — between sections.
  static const double xxl = 32;

  /// 40 — between page sections.
  static const double section = 40;

  /// 48 — a large gap, under a page header.
  static const double xxxl = 48;

  /// 64 — hero spacing on large screens.
  static const double huge = 64;

  /// Every step by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'none': none,
    'xxs': xxs,
    'xs': xs,
    'sm': sm,
    'md': md,
    'lg': lg,
    'lgPlus': lgPlus,
    'xl': xl,
    'xxl': xxl,
    'section': section,
    'xxxl': xxxl,
    'huge': huge,
  };

  /// The page margin on phones (16).
  static const double page = lg;

  /// Standard page insets: 16 on both sides, directional.
  static const EdgeInsetsDirectional pageInsets =
      EdgeInsetsDirectional.symmetric(horizontal: page);

  /// A 4dp gap. Gap widgets work in rows and columns, so layouts never use
  /// raw SizedBox literals.
  static const SizedBox gapXs = SizedBox(width: xs, height: xs);

  /// An 8dp gap.
  static const SizedBox gapSm = SizedBox(width: sm, height: sm);

  /// A 12dp gap.
  static const SizedBox gapMd = SizedBox(width: md, height: md);

  /// A 16dp gap.
  static const SizedBox gapLg = SizedBox(width: lg, height: lg);

  /// A 24dp gap.
  static const SizedBox gapXl = SizedBox(width: xl, height: xl);

  /// A 32dp gap.
  static const SizedBox gapXxl = SizedBox(width: xxl, height: xxl);
}
