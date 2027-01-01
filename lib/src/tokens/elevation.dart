import 'package:flutter/painting.dart';

import 'colors.dart';

/// Elevation. Contrast is flat: surfaces separate by a hairline border or a
/// surface step, never by shadow. Only things that float above the page —
/// menus, toasts, dialogs, sheets — cast a shadow, and in dark theme even
/// they use an outline, because shadows vanish on black.
///
/// Use for: floating surfaces only. Don't use for: cards, buttons, bars.
abstract final class ContrastElevation {
  /// 0 — everything on the page.
  static const double flat = 0;

  /// 3 — the Material elevation of floating surfaces (menus, dialogs,
  /// sheets, toasts). Tint is off, so this only drives the shadow.
  static const double floating = 3;

  /// 1 — controls on photos, so they hold on any image.
  static const double onImage = 1;

  /// 16 — the blur radius behind a frosted surface.
  static const double frostedBlur = 16;

  /// Every level by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'flat': flat,
    'floating': floating,
    'onImage': onImage,
    'frostedBlur': frostedBlur,
  };

  /// The shadow of a floating surface in [colors] (empty in dark theme).
  static List<BoxShadow> floatingShadow(ContrastColors colors) => colors.isDark
      ? const []
      : [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];

  /// The outline of a floating surface: a subtle border in dark theme,
  /// none in light (the shadow does the work).
  static BorderSide floatingBorder(ContrastColors colors) =>
      colors.isDark ? BorderSide(color: colors.borderSubtle) : BorderSide.none;
}
