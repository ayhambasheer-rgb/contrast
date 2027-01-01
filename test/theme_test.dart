import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  group('ContrastTheme.material', () {
    test('builds a complete light M3 theme', () {
      final t = ContrastTheme.material(ContrastTheme.light);
      expect(t.useMaterial3, isTrue);
      expect(t.brightness, Brightness.light);
      expect(t.colorScheme.primary, ContrastPalette.black);
      expect(t.colorScheme.onPrimary, ContrastPalette.white);
      expect(t.scaffoldBackgroundColor, ContrastPalette.grey50);
      expect(t.extension<ContrastTheme>(), isNotNull);
      expect(t.materialTapTargetSize, MaterialTapTargetSize.padded);
    });

    test('builds a complete dark M3 theme', () {
      final t = ContrastTheme.material(ContrastTheme.dark);
      expect(t.brightness, Brightness.dark);
      expect(t.colorScheme.primary, ContrastPalette.white);
      expect(t.scaffoldBackgroundColor, ContrastPalette.black);
      expect(t.colorScheme.onSurface, ContrastPalette.white);
    });

    test('defaults to light', () {
      expect(
        ContrastTheme.material().colorScheme.surface,
        ContrastColors.light.canvas,
      );
    });

    test('every scheme colour is achromatic (no hue)', () {
      for (final theme in [ContrastTheme.light, ContrastTheme.dark]) {
        for (final color in theme.colors.roles.values) {
          expect(
            (color.r - color.g).abs() < 1e-6 &&
                (color.g - color.b).abs() < 1e-6,
            isTrue,
            reason: '$color has a hue',
          );
        }
      }
    });

    test('light and dark share the same roles', () {
      expect(ContrastColors.light.roles.keys, ContrastColors.dark.roles.keys);
    });

    test('a custom palette reaches Material component themes', () {
      const ink = Color(0xFF111111);
      const paper = Color(0xFFF7F7F7);
      final custom = ContrastTheme.light.copyWith(
        colors: ContrastColors.light.copyWith(
          action: ink,
          selected: ink,
          canvas: paper,
          textPrimary: ink,
        ),
      );
      final t = ContrastTheme.material(custom);
      expect(t.colorScheme.primary, ink);
      expect(t.scaffoldBackgroundColor, paper);
      expect(t.sliderTheme.activeTrackColor, ink);
      expect(t.badgeTheme.backgroundColor, ink);
      expect(t.filledButtonTheme.style!.backgroundColor!.resolve({}), ink);
      // A chosen chip is an outline on the pale fill, never the solid ink.
      final chipFill = t.chipTheme.color!.resolve({WidgetState.selected});
      expect(chipFill, ContrastColors.light.surfaceSelected);
      expect(t.navigationRailTheme.indicatorColor, ink);
      expect(t.extension<ContrastTheme>()!.colors.action, ink);
    });

    test('a custom typography reaches the text theme', () {
      final type = ContrastTypography.withFamily(
        'Inter',
        fallback: const ['Noto Sans Arabic'],
      );
      final t = ContrastTheme.material(
        ContrastTheme.light.copyWith(typography: type),
      );
      expect(t.textTheme.titleLarge!.fontFamily, 'Inter');
      expect(t.textTheme.bodyLarge!.fontFamilyFallback, ['Noto Sans Arabic']);
      expect(t.textTheme.titleLarge!.fontSize, 22);
      expect(type.all.length, 15);
    });

    test('every type style has line height >= 1.4', () {
      for (final e in ContrastTypography.standard.all.entries) {
        expect(e.value.height, greaterThanOrEqualTo(1.4), reason: e.key);
      }
    });

    test('emphasis: regular becomes semibold, anything heavier bold', () {
      final t = ContrastTypography.standard;
      expect(t.bodyLarge.emphasized.fontWeight, ContrastWeight.semibold);
      expect(t.labelLarge.emphasized.fontWeight, ContrastWeight.bold);
      expect(t.titleLarge.emphasized.fontWeight, ContrastWeight.bold);
    });

    testWidgets('components read a custom theme from context', (tester) async {
      const ink = Color(0xFF222222);
      late ContrastColors read;
      await pumpContrast(
        tester,
        Builder(
          builder: (context) {
            read = context.colors;
            return ContrastButton(label: 'Go', onPressed: () {});
          },
        ),
        theme: ContrastTheme.light.copyWith(
          colors: ContrastColors.light.copyWith(action: ink),
        ),
      );
      expect(read.action, ink);
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, ink);
    });

    testWidgets('a custom font reaches component text', (tester) async {
      await pumpContrast(
        tester,
        ContrastButton(label: 'Styled', onPressed: () {}),
        theme: ContrastTheme.light.copyWith(
          typography: ContrastTypography.withFamily('Inter'),
        ),
      );
      final text = tester.widget<RichText>(
        find.descendant(
          of: find.text('Styled'),
          matching: find.byType(RichText),
        ),
      );
      expect(text.text.style!.fontFamily, 'Inter');
    });
  });

  group('colour contrast', () {
    for (final colors in [ContrastColors.light, ContrastColors.dark]) {
      final mode = colors.isDark ? 'dark' : 'light';
      for (final pair in colors.pairs) {
        test('$mode · ${pair.name} ≥ ${pair.minimum}', () {
          expect(
            pair.ratio,
            greaterThanOrEqualTo(pair.minimum),
            reason: '${pair.ratio.toStringAsFixed(2)}:1',
          );
        });
      }
    }

    test('black on white is 21:1', () {
      expect(
        ContrastColors.contrastRatio(
          ContrastPalette.black,
          ContrastPalette.white,
        ),
        closeTo(21, 0.01),
      );
    });
  });

  group('tokens', () {
    test('spacing sits on the 4dp grid (except xxs)', () {
      for (final e in ContrastSpace.all.entries) {
        if (e.key == 'xxs') continue;
        expect(e.value % 4, 0, reason: e.key);
      }
    });

    test('touch minimum is 48dp', () {
      expect(ContrastSize.minTouch, 48);
      expect(ContrastSize.controlMd, greaterThanOrEqualTo(48));
    });

    test('motion durations', () {
      expect(ContrastMotion.fast, const Duration(milliseconds: 150));
      expect(ContrastMotion.normal, const Duration(milliseconds: 250));
      expect(ContrastMotion.slow, const Duration(milliseconds: 350));
    });

    testWidgets('ContrastMotion.of respects disableAnimations', (tester) async {
      late Duration d;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              d = ContrastMotion.of(context, ContrastMotion.slow);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(d, Duration.zero);
    });

    test('floating shadow only in light', () {
      expect(
        ContrastElevation.floatingShadow(ContrastColors.light),
        isNotEmpty,
      );
      expect(ContrastElevation.floatingShadow(ContrastColors.dark), isEmpty);
    });
  });
}
