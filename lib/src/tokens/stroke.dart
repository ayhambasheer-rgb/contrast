/// Stroke widths. In a monotone system, stroke weight is a signal: 1dp is
/// structure, 1.5dp is what you chose, 2dp is focus, error or status.
///
/// Use for: borders, dividers, outlines, rings, icon-free indicators.
abstract final class ContrastStroke {
  /// 1 — dividers, card outlines, resting chips and buttons.
  static const double hairline = 1;

  /// 1.5 — the outline of a chosen chip, segment, option, card or tile.
  static const double selected = 1.5;

  /// 2 — checkbox and radio rings, focused and error fields, status
  /// notices, the destructive outline.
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
    'selected': selected,
    'strong': strong,
    'focus': focus,
    'focusGap': focusGap,
    'indicator': indicator,
    'bar': bar,
  };
}
