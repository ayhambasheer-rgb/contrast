import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

import 'demo.dart';

class FoundationsPage extends StatelessWidget {
  const FoundationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return DemoPage(
      children: [
        Text('Contrast', style: t.displaySmall),
        ContrastSpace.gapSm,
        Text(
          'A monotone baseline design system. Black, white and a neutral grey '
          'ramp — hierarchy by weight and space, state by fill and stroke, '
          'status by icon and words. Never by hue.',
          style: t.bodyLarge.copyWith(color: c.textSecondary),
        ),
        ContrastSpace.gapXxl,
        const DemoSection(
          title: 'Palette',
          note: 'Raw values. Components never read these directly.',
          child: _Ramp(),
        ),
        DemoSection(
          title: 'Colour roles',
          note:
              '${c.isDark ? 'Dark' : 'Light'} theme. Every role has a light '
              'and a dark value; components read roles only.',
          child: const _Roles(),
        ),
        const DemoSection(
          title: 'Contrast ratios',
          note:
              'Every promised pair, measured live. Text pairs need 4.5:1, '
              'UI strokes 3:1 (WCAG 2.2 AA).',
          child: _Pairs(),
        ),
        const DemoSection(
          title: 'Type scale',
          note: 'System font by default. Leading ≥ 1.4 for every script.',
          child: _TypeScale(),
        ),
        const DemoSection(
          title: 'Spacing',
          note: '4/8 grid.',
          child: _Spacing(),
        ),
        const DemoSection(
          title: 'Radius & shape',
          note:
              'Pills for controls; rounded rectangles for containers. Semantic radii below are what components use.',
          child: _Radius(),
        ),
        const DemoSection(
          title: 'Stroke',
          note:
              '1dp is structure; 1.5dp is what you chose; 2dp is focus, error or status.',
          child: _Stroke(),
        ),
        const DemoSection(
          title: 'Elevation',
          note:
              'Flat by default. Only floating surfaces cast a shadow (an outline in dark).',
          child: _Elevation(),
        ),
        const DemoSection(
          title: 'Motion',
          note: 'Short and functional. Collapses to 0 with reduce motion.',
          child: _Motion(),
        ),
        const DemoSection(title: 'Status without colour', child: _Status()),
        const DemoSection(
          title: 'Icons',
          note:
              'Hugeicons stroke-rounded, named by meaning, drawn with ContrastIcon. Back, forward, chevrons, external, logout and send mirror in RTL.',
          child: _Icons(),
        ),
      ],
    );
  }
}

class _Ramp extends StatelessWidget {
  const _Ramp();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ContrastSpace.sm,
    runSpacing: ContrastSpace.sm,
    children: [
      // contrast-ignore: palette-in-ui — this page documents the raw ramp.
      for (final e in ContrastPalette.ramp.entries)
        _Swatch(name: e.key, color: e.value),
    ],
  );
}

String _hex(Color c) {
  final hex =
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  return c.a < 1 ? '$hex @ ${(c.a * 100).round()}%' : hex;
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 104,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: ContrastSize.controlLg,
            decoration: BoxDecoration(
              color: color,
              borderRadius: ContrastRadius.mdAll,
              border: Border.all(color: c.borderSubtle),
            ),
          ),
          ContrastSpace.gapXs,
          Text(name, style: context.type.labelMedium),
          Text(
            _hex(color),
            style: context.type.bodySmall.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Roles extends StatelessWidget {
  const _Roles();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ContrastSpace.sm,
    runSpacing: ContrastSpace.md,
    children: [
      for (final e in context.colors.roles.entries)
        _Swatch(name: e.key, color: e.value),
    ],
  );
}

class _Pairs extends StatelessWidget {
  const _Pairs();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ContrastCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final p in c.pairs)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ContrastSpace.lg,
                vertical: ContrastSpace.sm,
              ),
              child: Row(
                children: [
                  Container(
                    width: ContrastSize.minTouch,
                    height: ContrastSize.avatarMd,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.background,
                      borderRadius: ContrastRadius.smAll,
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: Text(
                      'Aa',
                      style: context.type.labelLarge.copyWith(
                        color: p.foreground,
                      ),
                    ),
                  ),
                  ContrastSpace.gapMd,
                  Expanded(child: Text(p.name, style: context.type.bodyMedium)),
                  Text(
                    '${p.ratio.toStringAsFixed(1)}:1',
                    style: context.type.labelMedium.tabular,
                  ),
                  ContrastSpace.gapSm,
                  ContrastTag(
                    label: p.passes ? 'Pass' : 'Fail',
                    status: p.passes
                        ? ContrastStatus.success
                        : ContrastStatus.error,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in context.type.all.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: ContrastSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${e.key} · ${e.value.fontSize!.toInt()} / ${e.value.height!.toStringAsFixed(2)} · w${e.value.fontWeight!.value}',
                  style: context.type.labelSmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? 'تصميم واضح بالأبيض والأسود'
                      : 'Clear design in black and white',
                  style: e.value,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Spacing extends StatelessWidget {
  const _Spacing();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final e in ContrastSpace.all.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.xs),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(e.key, style: context.type.labelMedium),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  e.value.toInt().toString(),
                  style: context.type.bodySmall.tabular,
                ),
              ),
              Container(
                width: e.value,
                height: ContrastSpace.lg,
                color: context.colors.textPrimary,
              ),
            ],
          ),
        ),
    ],
  );
}

class _Radius extends StatelessWidget {
  const _Radius();

  @override
  Widget build(BuildContext context) {
    Widget sample(String label, double radius, double width) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: width,
          height: ContrastSize.controlLg,
          decoration: BoxDecoration(
            border: Border.all(
              color: context.colors.textPrimary,
              width: ContrastStroke.strong,
            ),
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        ContrastSpace.gapXs,
        Text(
          '$label ${radius >= ContrastRadius.full ? 'full' : radius.toInt()}',
          style: context.type.labelSmall,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoLabel('Scale'),
        Wrap(
          spacing: ContrastSpace.lg,
          runSpacing: ContrastSpace.lg,
          children: [
            for (final e in ContrastRadius.all.entries)
              sample(e.key, e.value, ContrastSize.controlLg),
          ],
        ),
        const DemoLabel('Semantic'),
        Wrap(
          spacing: ContrastSpace.lg,
          runSpacing: ContrastSpace.lg,
          children: [
            for (final e in ContrastRadius.semantic.entries)
              sample(e.key, e.value, ContrastSize.controlLg * 2),
          ],
        ),
      ],
    );
  }
}

class _Stroke extends StatelessWidget {
  const _Stroke();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final e in ContrastStroke.all.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.sm),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                child: Text(
                  '${e.key} ${e.value.toString().replaceFirst(RegExp(r'\.0$'), '')}',
                  style: context.type.labelMedium,
                ),
              ),
              Expanded(
                child: Container(
                  height: e.value,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _Elevation extends StatelessWidget {
  const _Elevation();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget box(String label, List<BoxShadow> shadow, BorderSide side) =>
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: ContrastRadius.lgAll,
              boxShadow: shadow,
              border: Border.fromBorderSide(side),
            ),
            child: Text(label, style: context.type.labelMedium),
          ),
        );
    return Row(
      children: [
        box('flat', const [], BorderSide(color: c.borderSubtle)),
        ContrastSpace.gapLg,
        box(
          'floating',
          ContrastElevation.floatingShadow(c),
          ContrastElevation.floatingBorder(c),
        ),
      ],
    );
  }
}

class _Motion extends StatefulWidget {
  const _Motion();

  @override
  State<_Motion> createState() => _MotionState();
}

class _MotionState extends State<_Motion> {
  bool _on = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in ContrastMotion.all.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: ContrastSpace.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    '${e.key} ${e.value.inMilliseconds}ms',
                    style: context.type.labelMedium,
                  ),
                ),
                Expanded(
                  child: AnimatedAlign(
                    alignment: _on
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    duration: ContrastMotion.of(context, e.value),
                    curve: ContrastMotion.standard,
                    child: Container(
                      width: ContrastSpace.xl,
                      height: ContrastSpace.xl,
                      decoration: BoxDecoration(
                        color: c.textPrimary,
                        borderRadius: ContrastRadius.smAll,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.sm),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Text('spring', style: context.type.labelMedium),
              ),
              Expanded(
                child: ContrastSpringBuilder(
                  value: _on ? 1 : -1,
                  builder: (context, v, mark) =>
                      Align(alignment: AlignmentDirectional(v, 0), child: mark),
                  child: Container(
                    width: ContrastSpace.xl,
                    height: ContrastSpace.xl,
                    decoration: BoxDecoration(
                      color: c.textPrimary,
                      borderRadius: ContrastRadius.smAll,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ContrastButton(
            label: 'Play motion',
            variant: ContrastButtonVariant.secondary,
            size: ContrastButtonSize.small,
            onPressed: () => setState(() => _on = !_on),
          ),
        ),
        if (ContrastMotion.reduced(context))
          const Padding(
            padding: EdgeInsets.only(top: ContrastSpace.sm),
            child: ContrastNotice(
              message: 'Reduce motion is on: durations are 0.',
            ),
          ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final s in ContrastStatus.values)
        Padding(
          padding: const EdgeInsets.only(bottom: ContrastSpace.sm),
          child: ContrastNotice(
            status: s,
            title: s.label,
            message: switch (s) {
              ContrastStatus.info => 'Icon + words + hairline outline.',
              ContrastStatus.success =>
                'Check icon + words + hairline outline.',
              ContrastStatus.warning => 'Triangle icon + words + 2dp outline.',
              ContrastStatus.error =>
                'Alert icon + words + 2dp outline + leading bar + bold title.',
            },
          ),
        ),
    ],
  );
}

class _Icons extends StatelessWidget {
  const _Icons();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: ContrastSpace.xs,
    runSpacing: ContrastSpace.xs,
    children: [
      for (final e in ContrastIcons.all.entries)
        ContrastTooltip(
          message: e.key,
          child: SizedBox.square(
            dimension: ContrastSize.minTouch,
            child: Center(child: ContrastIcon(e.value)),
          ),
        ),
    ],
  );
}
