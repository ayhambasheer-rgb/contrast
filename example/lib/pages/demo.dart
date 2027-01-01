import 'dart:math' as math;

import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// A titled gallery section with an optional note and a body.
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    required this.child,
    this.note,
  });

  final String title;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ContrastSpace.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.type.headlineSmall),
        ),
        if (note != null) ...[
          ContrastSpace.gapXs,
          Text(
            note!,
            style: context.type.bodyMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
        ContrastSpace.gapLg,
        child,
      ],
    ),
  );
}

/// A small caption above a demo variant.
class DemoLabel extends StatelessWidget {
  const DemoLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: ContrastSpace.md,
      bottom: ContrastSpace.sm,
    ),
    child: Text(
      text.toUpperCase(),
      style: context.type.labelSmall.copyWith(
        color: context.colors.textSecondary,
      ),
    ),
  );
}

/// The standard page scroll view.
class DemoPage extends StatelessWidget {
  const DemoPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    // The scaffold adds the floating island's height to the bottom padding
    // (extendBody), so the last section scrolls clear of it.
    padding: EdgeInsets.fromLTRB(
      ContrastSpace.lg,
      ContrastSpace.xl,
      ContrastSpace.lg,
      ContrastSpace.xxxl + MediaQuery.paddingOf(context).bottom,
    ),
    children: children,
  );
}

/// The Contrast mark: a half ring and the half disc that answers it, on one
/// cut. The same drawing as `docs/brand/mark.svg`; it never mirrors in RTL.
class DemoMark extends StatelessWidget {
  const DemoMark({super.key, this.size = ContrastSize.iconMd});

  /// The height and width of its square.
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(context.colors.textPrimary),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    // A 32-unit grid: radii 16 and 8, the cut at x = 20.
    final u = size.shortestSide / 32;
    Rect disc(double r) =>
        Rect.fromCircle(center: Offset(20 * u, 16 * u), radius: r * u);
    final path = Path()
      ..addArc(disc(16), math.pi / 2, math.pi)
      ..arcTo(disc(8), math.pi * 1.5, -math.pi, false)
      ..close()
      ..addArc(disc(8), -math.pi / 2, math.pi)
      ..close();
    canvas.drawPath(path, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.ink != ink;
}

/// A monotone hero carousel with text-only slides.
class DemoCarousel extends StatelessWidget {
  const DemoCarousel({super.key});

  static const _slides = [
    ('New season', 'Quiet essentials in black and white'),
    ('Free delivery', 'On every order over 50'),
    ('Members', 'Early access to every drop'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ContrastCarousel(
      count: _slides.length,
      itemBuilder: (context, i) {
        final dark = i.isEven;
        final fg = dark ? c.onSurfaceInverse : c.textPrimary;
        return Container(
          color: dark ? c.surfaceInverse : c.surfaceSelected,
          padding: const EdgeInsets.all(ContrastSpace.xl),
          alignment: AlignmentDirectional.bottomStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _slides[i].$1,
                style: context.type.headlineSmall.copyWith(color: fg),
              ),
              Text(
                _slides[i].$2,
                style: context.type.bodyMedium.copyWith(color: fg),
              ),
            ],
          ),
        );
      },
    );
  }
}
