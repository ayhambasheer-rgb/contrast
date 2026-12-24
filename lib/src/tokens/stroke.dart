/// Stroke widths. In a monotone system, stroke weight is a signal: 1dp is
/// structure, 2dp means "this one" — selected, in error, focused, status.
///
/// Use for: borders, dividers, outlines, rings, icon-free indicators.
abstract final class ContrastStroke {
  /// 1 — dividers, card outlines, idle field and secondary button borders.
  static const double hairline = 1;

  /// 2 — selected choices, error fields, status notices, active tab
  /// indicator, destructive outline.
  static const double strong = 2;

  /// 2 — the focus ring width.
  static const double focus = 2;

  /// 2 — the gap between a control and its focus ring.
  static const double focusGap = 2;

  /// 3 — reserved for underline indicators. Contrast tabs use a filled
  /// pill instead; kept for products that need an underline.
  static const double indicator = 3;

  /// 4 — the solid leading bar of an error notice.
  static const double bar = 4;

  /// Every width by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'hairline': hairline,
    'strong': strong,
    'focus': focus,
    'focusGap': focusGap,
    'indicator': indicator,
    'bar': bar,
  };
}
