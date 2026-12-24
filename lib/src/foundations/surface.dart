import 'package:flutter/widgets.dart';

import '../theme/contrast_theme.dart';

/// Tells the fields inside it that they sit on a filled surface (a muted
/// card, a grey canvas sheet), so they flip their fill from
/// [ContrastColors.surfaceMuted] to [ContrastColors.surface] and stay
/// visible — the "white on a filled surface" rule.
///
/// [ContrastCard] (filled variant) and [ContrastSheet] (canvas variant) set
/// it for you. Wrap any other filled container that holds fields.
class ContrastSurfaceScope extends InheritedWidget {
  /// Marks [child] as sitting on a filled surface when [filled].
  const ContrastSurfaceScope({
    super.key,
    required this.filled,
    required super.child,
  });

  /// Whether the surface behind [child] is filled (muted or canvas grey).
  final bool filled;

  /// Whether the nearest scope is filled (false outside any scope).
  static bool filledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ContrastSurfaceScope>()
          ?.filled ??
      false;

  /// The fill a field should use here: [ContrastColors.surfaceMuted] on the
  /// canvas and on white surfaces, [ContrastColors.surface] on a filled one.
  static Color fieldFill(BuildContext context) =>
      filledOf(context) ? context.colors.surface : context.colors.surfaceMuted;

  @override
  bool updateShouldNotify(ContrastSurfaceScope old) => old.filled != filled;
}
