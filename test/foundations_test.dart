import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  group('ContrastFormat', () {
    test('groups numbers', () {
      expect(ContrastFormat.number(1234567), '1,234,567');
      expect(ContrastFormat.number(1234.5, decimals: 2), '1,234.50');
      expect(ContrastFormat.number(-42), '−42');
      expect(
        ContrastFormat.number(
          1234.5,
          decimals: 1,
          separator: '.',
          decimalMark: ',',
        ),
        '1.234,5',
      );
    });

    test('compacts counts', () {
      expect(ContrastFormat.compact(950), '950');
      expect(ContrastFormat.compact(1200), '1.2K');
      expect(ContrastFormat.compact(3400000), '3.4M');
      expect(ContrastFormat.compact(1000), '1K');
    });

    test('caps badge counts', () {
      expect(ContrastFormat.badgeCount(7), '7');
      expect(ContrastFormat.badgeCount(120), '99+');
    });

    test('formats currency with an isolated amount', () {
      final s = ContrastFormat.currency(1299.5, 'USD');
      expect(s, '${ContrastFormat.fsi}USD 1,299.50${ContrastFormat.pdi}');
      expect(
        ContrastFormat.currency(5, 'EUR', symbol: '€', symbolAfter: true),
        endsWith(' €${ContrastFormat.pdi}'),
      );
    });

    test('dates and plurals', () {
      expect(ContrastFormat.isoDate(DateTime(2027, 1, 5)), '2027-01-05');
      expect(ContrastFormat.plural(1, 'item'), '1 item');
      expect(ContrastFormat.plural(1200, 'item'), '1,200 items');
      expect(ContrastFormat.percent(0.425), '43%');
    });
  });

  group('ContrastTappable', () {
    testWidgets('activates by tap, Enter and Space', (tester) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpContrast(
        tester,
        ContrastTappable(
          focusNode: node,
          semanticLabel: 'Swatch',
          onTap: () => taps++,
          child: const SizedBox.square(dimension: ContrastSize.minTouch),
        ),
      );
      await tester.tap(find.byType(ContrastTappable));
      expect(taps, 1);
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 3);
    });

    testWidgets('shows the focus ring with keyboard focus', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpContrast(
        tester,
        ContrastTappable(
          focusNode: node,
          semanticLabel: 'Tile',
          onTap: () {},
          child: const SizedBox.square(dimension: ContrastSize.minTouch),
        ),
      );
      ContrastFocusRing ring() =>
          tester.widget<ContrastFocusRing>(find.byType(ContrastFocusRing));
      expect(ring().visible, isFalse);
      node.requestFocus();
      // Any key press switches Flutter into keyboard (traditional)
      // highlight mode, as on a real device.
      await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(ring().visible, isTrue);
    });

    testWidgets('Tab moves focus between tappables', (tester) async {
      final a = FocusNode();
      final b = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      await pumpContrast(
        tester,
        Column(
          children: [
            ContrastTappable(
              focusNode: a,
              semanticLabel: 'A',
              onTap: () {},
              child: const SizedBox.square(dimension: ContrastSize.minTouch),
            ),
            ContrastTappable(
              focusNode: b,
              semanticLabel: 'B',
              onTap: () {},
              child: const SizedBox.square(dimension: ContrastSize.minTouch),
            ),
          ],
        ),
      );
      a.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(b.hasFocus, isTrue);
    });

    testWidgets('disabled is skipped and announced', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpContrast(
        tester,
        const ContrastTappable(
          semanticLabel: 'Off',
          child: SizedBox.square(dimension: ContrastSize.minTouch),
        ),
      );
      expect(
        tester.getSemantics(find.byType(ContrastTappable)),
        matchesSemantics(label: 'Off', isButton: true, hasEnabledState: true),
      );
      handle.dispose();
    });

    testWidgets('buttons show the focus ring with keyboard focus', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      var pressed = false;
      await pumpContrast(
        tester,
        ContrastButton(
          label: 'Focus me',
          focusNode: node,
          onPressed: () => pressed = true,
        ),
      );
      node.requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(
        tester
            .widget<ContrastFocusRing>(find.byType(ContrastFocusRing))
            .visible,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, isTrue);
    });
  });

  test('every status has an icon and a word', () {
    for (final s in ContrastStatus.values) {
      expect(s.label, isNotEmpty);
      expect(ContrastIcons.all.containsValue(s.icon), isTrue);
    }
  });
}
