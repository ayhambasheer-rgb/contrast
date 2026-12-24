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
    padding: const EdgeInsets.fromLTRB(
      ContrastSpace.lg,
      ContrastSpace.xl,
      ContrastSpace.lg,
      ContrastSpace.xxxl,
    ),
    children: children,
  );
}
