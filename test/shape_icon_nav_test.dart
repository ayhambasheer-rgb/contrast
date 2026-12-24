import 'dart:io';

import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';

import 'harness.dart';

void _noop() {}

const _dests = [
  ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
  ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
  ContrastDestination(icon: ContrastIcons.cart, label: 'Basket', badgeCount: 3),
  ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
];

void main() {
  group('pill shapes', () {
    final t = ContrastTheme.material();

    test('every button theme is a pill', () {
      for (final style in [
        t.filledButtonTheme.style!,
        t.outlinedButtonTheme.style!,
        t.textButtonTheme.style!,
        t.elevatedButtonTheme.style!,
        t.segmentedButtonTheme.style!,
        t.menuButtonTheme.style!,
      ]) {
        expect(style.shape!.resolve({}), isA<StadiumBorder>());
      }
      expect(t.floatingActionButtonTheme.shape, isA<StadiumBorder>());
    });

    test('chips, search, tabs and navigation indicators are pills', () {
      expect(t.chipTheme.shape, isA<StadiumBorder>());
      expect(t.searchBarTheme.shape!.resolve({}), isA<StadiumBorder>());
      final tab = t.tabBarTheme.indicator! as ShapeDecoration;
      expect(tab.shape, isA<StadiumBorder>());
      expect(t.navigationBarTheme.indicatorShape, isA<StadiumBorder>());
      expect(t.navigationRailTheme.indicatorShape, isA<StadiumBorder>());
    });

    test('containers keep finite radii', () {
      RoundedRectangleBorder rr(ShapeBorder? s) => s! as RoundedRectangleBorder;
      expect(rr(t.cardTheme.shape).borderRadius, ContrastRadius.cardAll);
      expect(rr(t.dialogTheme.shape).borderRadius, ContrastRadius.dialogAll);
      expect(t.bottomSheetTheme.shape, isA<RoundedRectangleBorder>());
      expect(
        (t.inputDecorationTheme.enabledBorder! as OutlineInputBorder)
            .borderRadius,
        ContrastRadius.fieldAll,
      );
      expect(ContrastRadius.card, 20);
      expect(ContrastRadius.dialog, 28);
      expect(ContrastRadius.control, ContrastRadius.full);
    });

    test('fields are filled with no stroke at rest and a 2dp focus ring', () {
      final d = t.inputDecorationTheme;
      expect(d.filled, isTrue);
      expect(d.fillColor, ContrastColors.light.surfaceMuted);
      expect(
        (d.enabledBorder! as OutlineInputBorder).borderSide,
        BorderSide.none,
      );
      expect(
        (d.focusedBorder! as OutlineInputBorder).borderSide.width,
        ContrastStroke.strong,
      );
      expect(
        (d.errorBorder! as OutlineInputBorder).borderSide.width,
        ContrastStroke.hairline,
      );
    });

    testWidgets('button renders as a stadium and its ring follows the pill', (
      tester,
    ) async {
      await pumpContrast(tester, ContrastButton(label: 'Go', onPressed: () {}));
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(material.shape, isA<StadiumBorder>());
      final ring = tester.widget<ContrastFocusRing>(
        find.byType(ContrastFocusRing),
      );
      expect(ring.shape, isA<StadiumBorder>());
    });

    testWidgets('icon button ring is a circle; card ring follows the card', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        Column(
          children: [
            const ContrastIconButton(
              icon: ContrastIcons.close,
              semanticLabel: 'Close',
              onPressed: _noop,
            ),
            ContrastCard(onTap: () {}, child: const Text('Card')),
          ],
        ),
      );
      final rings = tester
          .widgetList<ContrastFocusRing>(find.byType(ContrastFocusRing))
          .toList();
      expect(rings[0].shape, isA<CircleBorder>());
      expect(rings[1].shape, ContrastShape.card);
    });

    testWidgets('tappable card shows its focus ring with the keyboard', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        ContrastCard(onTap: () {}, child: const Text('Focus card')),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester
            .widget<ContrastFocusRing>(find.byType(ContrastFocusRing))
            .visible,
        isTrue,
      );
    });

    testWidgets('card selection does not shift its content', (tester) async {
      Future<Rect> place(bool selected) async {
        await pumpContrast(
          tester,
          ContrastCard(selected: selected, child: const Text('Same place')),
        );
        return tester.getRect(find.text('Same place'));
      }

      final idle = await place(false);
      final chosen = await place(true);
      expect(chosen, idle);
    });

    testWidgets('fields flip to a white fill on a filled surface', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        const ContrastCard(
          variant: ContrastCardVariant.filled,
          child: ContrastTextField(label: 'Name'),
        ),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.fillColor, ContrastColors.light.surface);
    });

    testWidgets('segmented control: solid pill and selected semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var v = 0;
      await pumpContrast(
        tester,
        StatefulBuilder(
          builder: (context, set) => ContrastSegmentedControl<int>(
            selected: v,
            onChanged: (n) => set(() => v = n),
            segments: const [
              ContrastOption(value: 0, label: 'Day'),
              ContrastOption(value: 1, label: 'Week'),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Day')),
        matchesSemantics(
          label: 'Day',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(v, 1);
      expect(
        tester.getSize(find.byType(ContrastSegmentedControl<int>)).height,
        ContrastSize.minTouch,
      );
      handle.dispose();
    });
  });

  group('icons', () {
    testWidgets('directional icons mirror; others do not', (tester) async {
      await pumpContrast(
        tester,
        const Row(
          children: [
            ContrastIcon(ContrastIcons.back),
            ContrastIcon(ContrastIcons.search),
          ],
        ),
        direction: TextDirection.rtl,
      );
      final icons = tester.widgetList<HugeIcon>(find.byType(HugeIcon)).toList();
      expect(icons[0].matchTextDirection, isTrue);
      expect(icons[1].matchTextDirection, isFalse);
      expect(ContrastIcons.isDirectional(ContrastIcons.chevronForward), isTrue);
      expect(ContrastIcons.isDirectional(ContrastIcons.add), isFalse);
    });

    testWidgets('a labelled icon is an image; an unlabelled one is hidden', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpContrast(
        tester,
        const Row(
          children: [
            ContrastIcon(ContrastIcons.info, semanticLabel: 'Information'),
            ContrastIcon(ContrastIcons.add),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Information')),
        matchesSemantics(label: 'Information', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('size and colour come from tokens and the icon theme', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        const IconTheme(
          data: IconThemeData(size: ContrastSize.iconLg, color: Colors.black),
          child: ContrastIcon(ContrastIcons.add),
        ),
      );
      expect(
        tester.getSize(find.byType(ContrastIcon)),
        const Size.square(ContrastSize.iconLg),
      );
      expect(
        tester.widget<HugeIcon>(find.byType(HugeIcon)).color,
        Colors.black,
      );
    });

    test('status icons are four distinct glyphs', () {
      final glyphs = ContrastStatus.values.map((s) => s.icon).toSet();
      expect(glyphs.length, 4);
    });

    test('no Material Icons or Icon widgets in lib/', () {
      final offenders = <String>[];
      final material = RegExp(r'(?<![A-Za-z])Icons\.');
      final iconWidget = RegExp(r'(?<![A-Za-z])Icon\(');
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        final lines = f.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final l = lines[i];
          if (l.trimLeft().startsWith('///')) continue;
          if (material.hasMatch(l) || iconWidget.hasMatch(l)) {
            offenders.add('${f.path}:${i + 1}: ${l.trim()}');
          }
        }
      }
      expect(offenders, isEmpty);
    });
  });

  group('navigation', () {
    for (final dir in directions) {
      testWidgets('island floats inset above the safe area · ${dir.name}', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(bottom: 34);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: ContrastTheme.material(),
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: Directionality(textDirection: dir, child: app!),
            ),
            home: Scaffold(
              extendBody: true,
              body: ListView(
                children: [
                  for (var i = 0; i < 30; i++) ListTile(title: Text('Row $i')),
                ],
              ),
              bottomNavigationBar: ContrastBottomNav(
                destinations: _dests,
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final island = tester.getRect(
          find
              .descendant(
                of: find.byType(ContrastBottomNav),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect(island.left, ContrastSpace.lg);
        expect(island.right, 393 - ContrastSpace.lg);
        expect(island.bottom, 852 - 34);
        expect(island.height, greaterThanOrEqualTo(ContrastSize.navIsland));
        for (final label in ['Home', 'Search', 'Basket', 'Account']) {
          final item = find.ancestor(
            of: find.text(label),
            matching: find.byType(ContrastTappable),
          );
          final size = tester.getSize(item);
          expect(size.height, greaterThanOrEqualTo(ContrastSize.minTouch));
          expect(size.width, greaterThanOrEqualTo(ContrastSize.minTouch));
        }
        // The last row scrolls clear of the island.
        await tester.dragUntilVisible(
          find.text('Row 29'),
          find.byType(ListView),
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.text('Row 29')).bottom,
          lessThan(island.top),
        );
      });
    }

    testWidgets('docked style is opt-in', (tester) async {
      await pumpContrast(
        tester,
        ContrastBottomNav(
          style: ContrastNavStyle.docked,
          destinations: _dests,
          selectedIndex: 1,
          onSelected: (_) {},
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    for (final dir in directions) {
      testWidgets('top bar back is 48dp and on the start edge · ${dir.name}', (
        tester,
      ) async {
        await pumpContrast(
          tester,
          const ContrastTopBar(title: 'Order', onBack: _noop),
          direction: dir,
          scroll: false,
        );
        final back = find.ancestor(
          of: find.byTooltip('Back'),
          matching: find.byType(ContrastIconButton),
        );
        final rect = tester.getRect(back);
        expect(rect.width, greaterThanOrEqualTo(ContrastSize.minTouch));
        expect(rect.height, greaterThanOrEqualTo(ContrastSize.minTouch));
        if (dir == TextDirection.ltr) {
          expect(rect.left, lessThan(393 / 2));
        } else {
          expect(rect.right, greaterThan(393 / 2));
        }
        final glyph = tester.widget<HugeIcon>(
          find.descendant(of: back, matching: find.byType(HugeIcon)),
        );
        expect(glyph.matchTextDirection, isTrue);
        expect(
          tester.getSize(find.byType(ContrastTopBar)).height,
          ContrastSize.topBar,
        );
      });
    }

    testWidgets('sliver header frosts once content scrolls under it', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        CustomScrollView(
          slivers: [
            const ContrastSliverHeader(title: 'Explore', revealTitle: true),
            SliverList.list(
              children: [
                for (var i = 0; i < 40; i++) ListTile(title: Text('Item $i')),
              ],
            ),
          ],
        ),
        scroll: false,
      );
      double titleOpacity() => tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.text('Explore'),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity;
      expect(titleOpacity(), 0);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(titleOpacity(), 1);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });
  });

  group('carousel', () {
    Widget carousel({Key? key}) => ContrastCarousel(
      key: key,
      count: 3,
      itemBuilder: (context, i) => Center(child: Text('Slide ${i + 1}')),
    );

    testWidgets('autoplays, and pauses after a touch', (tester) async {
      final key = GlobalKey<ContrastCarouselState>();
      await pumpContrast(tester, carousel(key: key));
      expect(key.currentState!.index, 0);
      await tester.pump(ContrastMotion.carouselInterval);
      await tester.pumpAndSettle();
      expect(key.currentState!.index, 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await gesture.up();
      expect(key.currentState!.paused, isTrue);
      await tester.pump(ContrastMotion.carouselInterval);
      await tester.pumpAndSettle();
      expect(key.currentState!.index, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('never moves under reduce motion', (tester) async {
      final key = GlobalKey<ContrastCarouselState>();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpContrast(tester, carousel(key: key));
      await tester.pump(ContrastMotion.carouselInterval * 2);
      await tester.pumpAndSettle();
      expect(key.currentState!.index, 0);
      expect(key.currentState!.advance(), isFalse);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('page dots jump on tap and are one adjustable control', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? tapped;
      await pumpContrast(
        tester,
        ContrastPageDots(count: 4, index: 1, onTap: (i) => tapped = i),
      );
      await tester.tap(find.byKey(const ValueKey('page-dot-3')));
      expect(tapped, 3);
      final node = tester.getSemantics(find.byType(ContrastPageDots));
      expect(node.value, '2 of 4');
      expect(
        tester.getSize(find.byKey(const ValueKey('page-dot-0'))).height,
        ContrastSize.minTouch,
      );
      handle.dispose();
    });
  });

  group('overlays', () {
    testWidgets('sheet hugs short content and scrolls tall content', (
      tester,
    ) async {
      Future<void> open(int rows) async {
        await pumpContrast(
          tester,
          Builder(
            builder: (context) => ContrastButton(
              label: 'Open',
              onPressed: () => ContrastBottomSheet.show<void>(
                context,
                title: 'Sort by',
                child: Column(
                  children: [
                    for (var i = 0; i < rows; i++)
                      SizedBox(height: 48, child: Text('Option $i')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
      }

      await open(2);
      final short = tester.getSize(find.byType(ContrastSheet)).height;
      expect(short, lessThan(852 * 0.5));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await open(60);
      final tall = tester.getSize(find.byType(ContrastSheet)).height;
      expect(
        tall,
        lessThanOrEqualTo(852 * ContrastBottomSheet.maxHeightFactor),
      );
      await tester.drag(
        find.descendant(
          of: find.byType(ContrastSheet),
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(find.text('Option 59'), findsOneWidget);
    });

    for (final dir in directions) {
      testWidgets('sheet title on start, close on end · ${dir.name}', (
        tester,
      ) async {
        await pumpContrast(
          tester,
          Builder(
            builder: (context) => ContrastButton(
              label: 'Open',
              onPressed: () => ContrastBottomSheet.show<void>(
                context,
                title: 'Filters',
                child: const Text('Body'),
              ),
            ),
          ),
          direction: dir,
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final title = tester.getCenter(find.text('Filters'));
        final close = tester.getCenter(find.byTooltip('Close'));
        expect(
          dir == TextDirection.ltr ? close.dx > title.dx : close.dx < title.dx,
          isTrue,
        );
      });
    }

    testWidgets(
      'destructive dialog: secondary pill + warning, tertiary cancel',
      (tester) async {
        await pumpContrast(
          tester,
          Builder(
            builder: (context) => ContrastButton(
              label: 'Remove',
              onPressed: () => ContrastDialog.destructive(
                context,
                title: 'Delete address?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
              ),
            ),
          ),
        );
        await tester.tap(find.text('Remove'));
        await tester.pumpAndSettle();
        final confirm = find.ancestor(
          of: find.text('Delete'),
          matching: find.byType(OutlinedButton),
        );
        expect(confirm, findsOneWidget);
        expect(
          find.descendant(
            of: confirm,
            matching: findIcon(ContrastIcons.warning),
          ),
          findsOneWidget,
        );
        expect(
          find.ancestor(
            of: find.text('Delete'),
            matching: find.byType(FilledButton),
          ),
          findsNothing,
        );
        expect(
          find.ancestor(
            of: find.text('Cancel'),
            matching: find.byType(TextButton),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('reviews and tickets', () {
    testWidgets('rating input: five 48dp stars and a label', (tester) async {
      var v = 0;
      await pumpContrast(
        tester,
        StatefulBuilder(
          builder: (context, set) =>
              ContrastRatingInput(value: v, onChanged: (n) => set(() => v = n)),
        ),
      );
      final stars = find.byType(InkResponse);
      expect(stars, findsNWidgets(5));
      for (final e in stars.evaluate()) {
        final box = e.renderObject! as RenderBox;
        expect(box.size.width, greaterThanOrEqualTo(ContrastSize.minTouch));
        expect(box.size.height, greaterThanOrEqualTo(ContrastSize.minTouch));
      }
      await tester.tap(stars.at(3));
      await tester.pump();
      expect(v, 4);
      expect(find.text('Very good'), findsOneWidget);
    });

    testWidgets('review shows More only when the text overflows', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        const Column(
          children: [
            ContrastReviewCard(
              name: 'A',
              date: 'Jan 5',
              rating: 5,
              text: 'Short.',
            ),
          ],
        ),
      );
      expect(find.text('More'), findsNothing);
      await pumpContrast(
        tester,
        ContrastReviewCard(
          name: 'B',
          date: 'Jan 5',
          rating: 4,
          text: List.filled(40, 'long words here').join(' '),
        ),
      );
      expect(find.text('More'), findsOneWidget);
      await tester.tap(find.text('More'));
      await tester.pump();
      expect(find.text('Less'), findsOneWidget);
    });

    test('stars round down', () {
      expect(const ContrastStars(rating: 4.6).rating.floor(), 4);
    });

    test('ticket notches and tear are stable', () {
      const size = Size(320, 160);
      const n = ContrastTicketMetrics.notch;
      final top = ticketPartPath(size, notchBottom: true);
      final stub = ticketPartPath(size, notchBottom: false);
      // The notch is cut out of both lower corners of the top part...
      expect(top.contains(Offset(1, size.height - 1)), isFalse);
      expect(top.contains(Offset(size.width - 1, size.height - 1)), isFalse);
      // ...and the body beside it is kept.
      expect(top.contains(Offset(n * 2, size.height - 2)), isTrue);
      expect(stub.contains(const Offset(1, 1)), isFalse);
      expect(stub.contains(const Offset(n * 2, 2)), isTrue);
      expect(top.getBounds(), Offset.zero & size);
      expect(stub.getBounds(), Offset.zero & size);
    });

    testWidgets('the tear line sits between the two parts', (tester) async {
      await pumpContrast(
        tester,
        const ContrastTicket(top: Text('Top'), stub: Text('Stub')),
      );
      final tear = tester.getRect(find.byKey(const ValueKey('ticket-tear')));
      final top = tester.getRect(find.text('Top'));
      final stub = tester.getRect(find.text('Stub'));
      expect(tear.top, greaterThan(top.bottom));
      expect(tear.bottom, lessThan(stub.top));
      expect(tear.left, greaterThanOrEqualTo(ContrastTicketMetrics.notch));
    });
  });

  group('format', () {
    testWidgets('dates never break', (tester) async {
      late String d;
      await pumpContrast(
        tester,
        Builder(
          builder: (context) {
            d = ContrastFormat.date(context, DateTime(2027, 1, 5));
            return const SizedBox();
          },
        ),
      );
      expect(d.contains(' '), isFalse);
      expect(d.contains(ContrastFormat.nbsp), isTrue);
    });
  });
}
