import 'package:flutter/widgets.dart';

import '../theme/contrast_theme.dart';

/// Tells the controls inside it what they sit on, so neutral fills never
/// disappear. In light the canvas and the neutral fill are the same grey:
///
/// * on the **canvas** (the default, outside any scope, and on a grey sheet
///   or a filled card) a field or secondary button is white;
/// * on a **white surface** (a card, sheet or dialog) it takes the neutral
///   fill.
///
/// It has a 3:1 edge on both.
///
/// [ContrastCard], [ContrastSheet] and [ContrastDialog] set it for you. Wrap
/// any other white container that holds fields with `filled: false`.
class ContrastSurfaceScope extends InheritedWidget {
  /// Marks [child] as sitting on a grey surface when [filled], on a white
  /// one when not.
  const ContrastSurfaceScope({
    super.key,
    required this.filled,
    required super.child,
  });

  /// Whether the surface behind [child] is grey (canvas or muted).
  final bool filled;

  /// Whether the nearest scope is grey. True outside any scope: the page
  /// itself is the grey canvas.
  static bool filledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ContrastSurfaceScope>()
          ?.filled ??
      true;

  /// The neutral fill to use here: [ContrastColors.surface] on grey,
  /// [ContrastColors.surfaceMuted] on white.
  static Color fieldFill(BuildContext context) =>
      filledOf(context) ? context.colors.surface : context.colors.surfaceMuted;

  /// The resting edge of a field: [ContrastColors.borderStrong] on grey and on
  /// white, as the two fills alone are too close to tell apart (WCAG 1.4.11).
  static BorderSide fieldSide(BuildContext context) =>
      BorderSide(color: context.colors.borderStrong);

  @override
  bool updateShouldNotify(ContrastSurfaceScope old) => old.filled != filled;
}
