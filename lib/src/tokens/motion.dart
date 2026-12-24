// contrast-ignore-file: raw-duration, raw-curve — this file defines the motion tokens.
import 'package:flutter/widgets.dart';

/// Motion: short, functional, never decorative. Motion explains a change
/// of state or place; it never delays the user.
///
/// Use [ContrastMotion.of] for every animation duration so the system
/// "reduce motion" setting collapses it to zero.
abstract final class ContrastMotion {
  /// 0ms — instant (reduce motion, or state with no spatial meaning).
  static const Duration instant = Duration.zero;

  /// 100ms — press feedback, focus rings, checkbox ticks.
  static const Duration fast = Duration(milliseconds: 100);

  /// 200ms — toggles, tabs, chips, fades, expand/collapse.
  static const Duration normal = Duration(milliseconds: 200);

  /// 300ms — sheets, dialogs, page transitions.
  static const Duration slow = Duration(milliseconds: 300);

  /// 1200ms — one loop of a skeleton shimmer or indeterminate spinner.
  static const Duration loop = Duration(milliseconds: 1200);

  /// 5s — how long a carousel slide stays before autoplay advances.
  static const Duration carouselInterval = Duration(seconds: 5);

  /// 8s — how long a carousel stays still after the user touches it.
  static const Duration carouselResume = Duration(seconds: 8);

  /// Every duration by name, for documentation and the gallery.
  static const Map<String, Duration> all = {
    'instant': instant,
    'fast': fast,
    'normal': normal,
    'slow': slow,
    'loop': loop,
    'carouselInterval': carouselInterval,
    'carouselResume': carouselResume,
  };

  /// Standard easing for on-screen changes.
  static const Curve standard = Curves.easeInOutCubic;

  /// Easing for elements entering the screen.
  static const Curve enter = Curves.easeOutCubic;

  /// Easing for elements leaving the screen.
  static const Curve exit = Curves.easeInCubic;

  /// Whether the platform asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or [instant] when the user asked for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? instant : duration;
}
