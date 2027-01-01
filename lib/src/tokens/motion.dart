// contrast-ignore-file: raw-duration, raw-curve — this file defines the motion tokens.
import 'package:flutter/widgets.dart';

/// Motion: short, functional, never decorative. Motion explains a change
/// of state or place; it never delays the user. Nothing moves while a screen
/// is idle: no autoplay, no shimmer.
///
/// Use [ContrastMotion.of] for every animation duration so the system
/// "reduce motion" setting collapses it to zero.
abstract final class ContrastMotion {
  /// 0ms — instant (reduce motion, or state with no spatial meaning).
  static const Duration instant = Duration.zero;

  /// 150ms — press feedback, ticks, small state changes.
  static const Duration fast = Duration(milliseconds: 150);

  /// 200ms — a line collapsing, a control settling.
  static const Duration quick = Duration(milliseconds: 200);

  /// 250ms — segments, tabs, expand/collapse, content swaps.
  static const Duration normal = Duration(milliseconds: 250);

  /// 350ms — sheets, page transitions, the navigation pill.
  static const Duration slow = Duration(milliseconds: 350);

  /// 1200ms — one loop of the typing hint or an indeterminate spinner.
  static const Duration loop = Duration(milliseconds: 1200);

  /// 3s — how long a toast stays.
  static const Duration toast = Duration(seconds: 3);

  /// 5s — how long a toast with an action stays.
  static const Duration toastWithAction = Duration(seconds: 5);

  /// 800ms — how long a pointer rests before a tooltip shows.
  static const Duration tooltipWait = Duration(milliseconds: 800);

  /// Every duration by name, for documentation and the gallery.
  static const Map<String, Duration> all = {
    'instant': instant,
    'fast': fast,
    'quick': quick,
    'normal': normal,
    'slow': slow,
    'loop': loop,
    'toast': toast,
    'toastWithAction': toastWithAction,
    'tooltipWait': tooltipWait,
  };

  /// Standard easing for on-screen changes.
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// Easing for elements entering the screen.
  static const Curve enter = Cubic(0.05, 0.7, 0.1, 1);

  /// Easing for elements leaving the screen.
  static const Curve exit = Cubic(0.3, 0, 0.8, 0.15);

  /// The spring for things that move between places and can be sent
  /// somewhere else on the way: the navigation pill, a segment, a slide. It
  /// settles in about 300ms, keeps its speed when its target changes, and
  /// never bounces.
  static final SpringDescription spring =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 300),
      );

  /// Whether the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or [instant] when the user asked for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? instant : duration;
}
