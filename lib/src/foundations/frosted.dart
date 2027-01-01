import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../tokens/tokens.dart';

/// Frosted glass: blurs what scrolls behind [child], clipped to the surface's
/// own shape.
///
/// Use for: a surface that floats over moving content — [ContrastBottomNav],
/// [ContrastActionBar], [ContrastSliverHeader] and [ContrastChatComposer] use
/// it. Don't use for: cards or decoration. Give [child] a translucent fill
/// ([ContrastOpacity.frosted]), and wrap the app in one `BackdropGroup` so
/// every blur on a screen shares a single backdrop read.
///
/// Tokens: [ContrastElevation.frostedBlur], [ContrastOpacity.frosted].
class ContrastFrosted extends StatelessWidget {
  /// Blurs the backdrop behind [child].
  const ContrastFrosted({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.enabled = true,
  });

  /// The surface, with its own translucent fill.
  final Widget child;

  /// The surface's corners; the blur never spills past them.
  final BorderRadius borderRadius;

  /// False skips the blur (an opaque surface, or nothing behind it yet).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final blur = BackdropFilter.grouped(
      enabled: enabled,
      filter: ImageFilter.blur(
        sigmaX: ContrastElevation.frostedBlur,
        sigmaY: ContrastElevation.frostedBlur,
      ),
      child: RepaintBoundary(child: child),
    );
    return borderRadius == BorderRadius.zero
        ? ClipRect(child: blur)
        : ClipRRect(borderRadius: borderRadius, child: blur);
  }
}
