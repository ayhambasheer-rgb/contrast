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

/// The Contrast mark: a half-black, half-white disc.
class DemoMark extends StatelessWidget {
  const DemoMark({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: ContrastSize.iconMd,
        height: ContrastSize.iconMd,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: c.textPrimary,
            width: ContrastStroke.strong,
          ),
          gradient: LinearGradient(
            colors: [c.textPrimary, c.textPrimary, c.canvas, c.canvas],
            stops: const [0, 0.5, 0.5, 1],
          ),
        ),
      ),
    );
  }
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
