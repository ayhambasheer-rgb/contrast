/// Opacities: state layers and scrims. A monotone system shows interaction
/// states with ink at low opacity over the surface, never with a hue.
abstract final class ContrastOpacity {
  /// 0.06 — hover layer (pointer devices).
  static const double hover = 0.06;

  /// 0.10 — focus layer, drawn in addition to the focus ring.
  static const double focus = 0.10;

  /// 0.12 — pressed layer.
  static const double pressed = 0.12;

  /// 0.16 — dragged layer.
  static const double dragged = 0.16;

  /// 0.38 — disabled content when no disabled role applies.
  static const double disabled = 0.38;

  /// 0.6 — custom marks while pressed ([ContrastTappable]).
  static const double pressedMark = 0.6;

  /// Every opacity by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'hover': hover,
    'focus': focus,
    'pressed': pressed,
    'dragged': dragged,
    'disabled': disabled,
    'pressedMark': pressedMark,
  };
}
