import 'package:flutter/widgets.dart';

/// Corner radii. Contrast is crisp: small radii on controls, a little more
/// on containers, full rounding only for pills and avatars.
///
/// Use for: every rounded corner. Don't use for: mixing radii inside one
/// component (inner radius = outer radius - inset).
abstract final class ContrastRadius {
  /// 0 — tables, dividers, full-bleed media.
  static const double none = 0;

  /// 4 — checkboxes, tags, badges, skeleton lines.
  static const double sm = 4;

  /// 8 — buttons, fields, chips, segmented controls, menus, tooltips.
  static const double md = 8;

  /// 12 — cards, notices, toasts.
  static const double lg = 12;

  /// 16 — dialogs and the top corners of bottom sheets.
  static const double xl = 16;

  /// 999 — pills, switches, avatars, progress tracks.
  static const double full = 999;

  /// Every step by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'none': none,
    'sm': sm,
    'md': md,
    'lg': lg,
    'xl': xl,
    'full': full,
  };

  /// [sm] on all corners.
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));

  /// [md] on all corners.
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));

  /// [lg] on all corners.
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));

  /// [xl] on all corners.
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));

  /// [full] on all corners.
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));

  /// [xl] on the top corners only (bottom sheets).
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
