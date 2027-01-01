import 'package:flutter/widgets.dart';

import '../theme/contrast_theme.dart';

/// Tells the controls inside it what they sit on, so neutral fills never
/// disappear. In light the canvas and the neutral fill are the same grey:
///
/// * on the **canvas** (the default, outside any scope, and on a grey sheet
///   or a filled card) a field or secondary button is white with a hairline;
/// * on a **white surface** (a card, sheet or dialog) it takes the neutral
///   fill.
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

  /// The resting outline of a field here: a hairline on grey, none on white,
  /// where the fill already shows.
  static BorderSide fieldSide(BuildContext context) => filledOf(context)
      ? BorderSide(color: context.colors.borderSubtle)
      : BorderSide.none;

  @override
  bool updateShouldNotify(ContrastSurfaceScope old) => old.filled != filled;
}
