/// Opacities: state layers, translucent surfaces and quiet marks. A monotone
/// system shows interaction with ink at low opacity over the surface, never
/// with a hue. There is no hover layer: Contrast is touch-first, and a
/// resting pointer changes nothing.
abstract final class ContrastOpacity {
  /// 0.10 — focus layer, drawn in addition to the focus ring.
  static const double focus = 0.10;

  /// 0.10 — pressed layer.
  static const double pressed = 0.10;

  /// 0.16 — dragged layer.
  static const double dragged = 0.16;

  /// 0.38 — disabled content when no disabled role applies.
  static const double disabled = 0.38;

  /// 0.72 — custom marks while pressed ([ContrastTappable]).
  static const double pressedMark = 0.72;

  /// 0.72 — secondary text on a solid fill (times in a sent bubble).
  static const double secondary = 0.72;

  /// 0.4 — inactive marks on photos and sheet handles.
  static const double inactive = 0.4;

  /// 0.45 — a whole option that cannot be chosen now.
  static const double unavailable = 0.45;

  /// 0.85 — a frosted surface over scrolling content.
  static const double frosted = 0.85;

  /// 0.3 — the resting dot of the typing hint.
  static const double pulseRest = 0.3;

  /// Every opacity by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'focus': focus,
    'pressed': pressed,
    'dragged': dragged,
    'disabled': disabled,
    'pressedMark': pressedMark,
    'secondary': secondary,
    'inactive': inactive,
    'unavailable': unavailable,
    'frosted': frosted,
    'pulseRest': pulseRest,
  };
}
