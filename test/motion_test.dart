import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] full-screen, with the given direction and motion setting.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool reduced = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: _theme,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: Directionality(textDirection: direction, child: app!),
    ),
    home: Scaffold(body: child),
  ),
);

// One object: a new theme on each pump would itself animate.
final _theme = ContrastTheme.material();

const _frame = Duration(milliseconds: 16);

void main() {
  group('ContrastSpringBuilder', () {
    final seen = <double>[];
    Widget spring(double value) => ContrastSpringBuilder(
      value: value,
      builder: (context, v, _) {
        seen.add(v);
        return const SizedBox();
      },
    );
    setUp(seen.clear);

    testWidgets('settles within 350ms and never bounces', (tester) async {
      await _pump(tester, spring(0));
      await _pump(tester, spring(1));
      await tester.pump();
      await tester.pump(ContrastMotion.slow);
      expect(seen.last, closeTo(1, 0.01));
      await tester.pumpAndSettle();
      expect(seen.last, 1);
      expect(seen.every((v) => v >= 0 && v <= 1.0001), isTrue);
    });

    testWidgets('keeps its speed when sent further on the way', (tester) async {
      await _pump(tester, spring(0));
      await _pump(tester, spring(1));
      for (var i = 0; i < 5; i++) {
        await tester.pump(_frame);
      }
      final before = seen[seen.length - 1] - seen[seen.length - 2];
      await _pump(tester, spring(3));
      await tester.pump(_frame);
      final after = seen[seen.length - 1] - seen[seen.length - 2];
      expect(before, greaterThan(0));
      expect(after, greaterThanOrEqualTo(before * 0.9));
      await tester.pumpAndSettle();
      expect(seen.last, 3);
    });

    testWidgets('jumps under reduce motion', (tester) async {
      await _pump(tester, spring(0), reduced: true);
      await _pump(tester, spring(1), reduced: true);
      // Already there, and idle from the next frame.
      expect(seen.last, 1);
      await tester.pump();
      await tester.pump();
      expect(seen, everyElement(anyOf(0, 1)));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('ContrastOpenCard', () {
    Object? result;
    Widget card() => Align(
      alignment: Alignment.topCenter,
      child: ContrastOpenCard<String>(
        onClosed: (r) => result = r,
        cardBuilder: (context, open) =>
            ContrastCard(onTap: open, child: const Text('Linen overshirt')),
        pageBuilder: (context, close) => ContrastListPage(
          title: 'Detail',
          onBack: close,
          children: [
            ContrastButton(label: 'Choose', onPressed: () => close('chosen')),
          ],
        ),
      ),
    );
    setUp(() => result = 'unset');

    testWidgets('opens the page, goes back and returns a result', (
      tester,
    ) async {
      await _pump(tester, card());
      await tester.tap(find.text('Linen overshirt'));
      await tester.pump();
      await tester.pump(ContrastMotion.slow ~/ 2);
      // Part-way, the page is still smaller than the screen.
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Detail'), findsNothing);
      expect(find.text('Linen overshirt'), findsOneWidget);
      expect(result, isNull);

      await tester.tap(find.text('Linen overshirt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(result, 'chosen');
    });

    testWidgets('uses the Contrast canvas and casts no shadow', (tester) async {
      await _pump(tester, card());
      await tester.tap(find.text('Linen overshirt'));
      await tester.pumpAndSettle();
      final page = tester.widgetList<Material>(
        find.ancestor(of: find.text('Detail'), matching: find.byType(Material)),
      );
      expect(page.every((m) => m.elevation == 0), isTrue);
      expect(
        page.map((m) => m.color).whereType<Color>(),
        everyElement(isIn(_greys)),
      );
    });

    testWidgets('opens at once under reduce motion', (tester) async {
      await _pump(tester, card(), reduced: true);
      await tester.tap(find.text('Linen overshirt'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Detail'), findsOneWidget);
      expect(tester.getRect(find.byType(ContrastListPage)).width, 800);
    });
  });

  group('ContrastStepSwitcher', () {
    Widget step(int i) => ContrastStepSwitcher(
      index: i,
      child: SizedBox.expand(
        child: Align(
          alignment: Alignment.topLeft,
          child: Text('Step $i', key: ValueKey('s$i')),
        ),
      ),
    );
    double x(WidgetTester t, int i) =>
        t.getTopLeft(find.byKey(ValueKey('s$i'))).dx;

    for (final d in TextDirection.values) {
      final end = d == TextDirection.ltr ? 1 : -1;
      testWidgets('next comes from the end side, back from the start · '
          '${d.name}', (tester) async {
        await _pump(tester, step(0), direction: d);
        final rest = x(tester, 0);
        await _pump(tester, step(1), direction: d);
        await tester.pump(ContrastMotion.normal ~/ 4);
        expect((x(tester, 1) - rest).sign, end);
        expect((x(tester, 0) - rest).sign, -end);
        await tester.pumpAndSettle();
        expect(x(tester, 1), rest);
        expect(find.byKey(const ValueKey('s0')), findsNothing);

        await _pump(tester, step(0), direction: d);
        await tester.pump(ContrastMotion.normal ~/ 4);
        expect((x(tester, 0) - rest).sign, -end);
        await tester.pumpAndSettle();
        expect(x(tester, 0), rest);
      });
    }

    testWidgets('swaps at once under reduce motion', (tester) async {
      await _pump(tester, step(0), reduced: true);
      await _pump(tester, step(1), reduced: true);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('s0')), findsNothing);
    });
  });

  group('ContrastTabSwitcher', () {
    Widget tabs(int i) => ContrastTabSwitcher(
      index: i,
      children: [
        ListView(
          children: [
            for (var n = 0; n < 60; n++)
              SizedBox(height: ContrastSize.minTouch, child: Text('Row $n')),
          ],
        ),
        const Center(child: ContrastTextField(label: 'Name')),
      ],
    );

    testWidgets('keeps scroll position and what was typed', (tester) async {
      await _pump(tester, tabs(0));
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      final row = tester.getTopLeft(find.text('Row 15')).dy;
      await _pump(tester, tabs(1));
      await tester.pumpAndSettle();
      expect(find.text('Row 15').hitTestable(), findsNothing);
      await tester.enterText(find.byType(EditableText), 'Noor');
      await _pump(tester, tabs(0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Row 15')).dy, row);
      await _pump(tester, tabs(1));
      await tester.pumpAndSettle();
      expect(find.text('Noor'), findsOneWidget);
    });

    testWidgets('builds a page when it is first shown', (tester) async {
      await _pump(tester, tabs(0));
      expect(find.byType(EditableText, skipOffstage: false), findsNothing);
      await _pump(tester, tabs(1));
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
    });

    testWidgets('the page that leaves cannot be tapped or read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, tabs(0));
      await _pump(tester, tabs(1));
      await tester.pump(ContrastMotion.normal ~/ 4);
      expect(find.text('Row 1').hitTestable(), findsNothing);
      expect(find.semantics.byLabel('Row 1'), findsNothing);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('changing tab twice quickly ends on the last one', (
      tester,
    ) async {
      await _pump(tester, tabs(0));
      await _pump(tester, tabs(1));
      await tester.pump(_frame * 3);
      await _pump(tester, tabs(0));
      await tester.pumpAndSettle();
      expect(find.text('Row 1').hitTestable(), findsOneWidget);
    });

    testWidgets('swaps at once under reduce motion', (tester) async {
      await _pump(tester, tabs(0), reduced: true);
      await _pump(tester, tabs(1), reduced: true);
      // Already swapped, and idle from the next frame.
      expect(find.text('Row 1').hitTestable(), findsNothing);
      await tester.pump();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}

final _greys = [
  ContrastColors.light.canvas,
  ContrastColors.light.surface,
  Colors.transparent,
];
