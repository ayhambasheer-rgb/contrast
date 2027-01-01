import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalogue.dart';
import 'harness.dart';

void _noop() {}

void main() {
  // ContrastToast is a function and is covered in 'behaviour' below.
  test('the catalogue covers every component', () {
    expect(catalogue.length, greaterThanOrEqualTo(77));
  });

  group('renders without overflow', () {
    for (final entry in catalogue.entries) {
      for (final dir in directions) {
        for (final scale in textScales) {
          testWidgets('${entry.key} · ${dir.name} · ${scale}x', (tester) async {
            await pumpContrast(
              tester,
              entry.value(),
              direction: dir,
              textScale: scale,
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  group('dark theme', () {
    for (final entry in catalogue.entries) {
      testWidgets('${entry.key} renders in dark', (tester) async {
        await pumpContrast(tester, entry.value(), theme: ContrastTheme.dark);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('accessibility guidelines', () {
    for (final entry in catalogue.entries) {
      for (final theme in [ContrastTheme.light, ContrastTheme.dark]) {
        final mode = theme.colors.isDark ? 'dark' : 'light';
        testWidgets('${entry.key} · $mode', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpContrast(tester, entry.value(), theme: theme);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });

  group('behaviour', () {
    testWidgets('a dialog can hold content that measures its box', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        const ContrastDialog(
          title: 'Your orders',
          content: ContrastTable(
            columns: [ContrastColumn('Order'), ContrastColumn('Items')],
            rows: [
              ContrastDataRow(cells: ['#1042', '3']),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('#1042'), findsOneWidget);
    });

    testWidgets('a short table hugs its columns', (tester) async {
      await pumpContrast(
        tester,
        const ContrastTable(
          columns: [ContrastColumn('Order'), ContrastColumn('Items')],
          rows: [
            ContrastDataRow(cells: ['#1042', '3']),
          ],
        ),
      );
      final columns = tester.getSize(find.byType(DataTable)).width;
      final box = tester.getSize(
        find.ancestor(
          of: find.byType(SingleChildScrollView).last,
          matching: find.byType(ClipRRect),
        ),
      );
      expect(columns, lessThan(300));
      expect(box.width, closeTo(columns, 2));
    });

    testWidgets('a one-word place on a ticket never breaks inside the word', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        const SizedBox(
          width: 300,
          child: ContrastTicketRoute(
            from: 'Warehouse',
            to: 'Home',
            middle: '1 day',
          ),
        ),
      );
      final word = tester.renderObject<RenderParagraph>(find.text('Warehouse'));
      expect(word.didExceedMaxLines, isFalse);
      expect(
        word.getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 9),
        ),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tonal icon button shows on the canvas and on a card', (
      tester,
    ) async {
      const button = ContrastIconButton(
        icon: ContrastIcons.filter,
        semanticLabel: 'Filter',
        variant: ContrastIconButtonVariant.tonal,
        onPressed: _noop,
      );
      Color? fill() => tester
          .widget<IconButton>(find.byType(IconButton))
          .style!
          .backgroundColor!
          .resolve(const {});
      await pumpContrast(tester, button);
      expect(fill(), ContrastColors.light.surface);
      await pumpContrast(tester, const ContrastCard(child: button));
      expect(fill(), ContrastColors.light.surfaceMuted);
    });

    testWidgets('button fires, and ignores taps while loading', (tester) async {
      var taps = 0;
      await pumpContrast(
        tester,
        Column(
          children: [
            ContrastButton(label: 'Go', onPressed: () => taps++),
            ContrastButton(
              label: 'Busy',
              onPressed: () => taps++,
              loading: true,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.tap(find.text('Busy'), warnIfMissed: false);
      expect(taps, 1);
      expect(find.bySemanticsLabel('Busy, loading'), findsOneWidget);
    });

    testWidgets('small buttons keep a 48dp hit area', (tester) async {
      await pumpContrast(
        tester,
        ContrastButton(
          label: 'Add',
          onPressed: () {},
          size: ContrastButtonSize.small,
        ),
      );
      final size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(ContrastSize.minTouch));
    });

    testWidgets('loading keeps the width of the button', (tester) async {
      Future<Size> size(bool loading) async {
        await pumpContrast(
          tester,
          Align(
            child: ContrastButton(
              label: 'Save changes',
              onPressed: () {},
              loading: loading,
            ),
          ),
        );
        return tester.getSize(find.byType(FilledButton));
      }

      expect(await size(true), await size(false));
    });

    testWidgets('the primary is 56 tall by default, the rest 48', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        Column(
          children: [
            ContrastButton(label: 'Pay', onPressed: () {}),
            ContrastButton(
              label: 'Back',
              variant: ContrastButtonVariant.secondary,
              onPressed: () {},
            ),
          ],
        ),
      );
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        ContrastSize.controlLg,
      );
      expect(
        tester.getSize(find.byType(OutlinedButton)).height,
        ContrastSize.controlMd,
      );
    });

    for (final dir in directions) {
      testWidgets('stepper: minus left of plus, a bin at the floor · '
          '${dir.name}', (tester) async {
        var v = 1;
        await pumpContrast(
          tester,
          StatefulBuilder(
            builder: (context, set) => ContrastQuantityStepper(
              value: v,
              semanticLabel: 'Shirt',
              onChanged: (n) => set(() => v = n),
            ),
          ),
          direction: dir,
        );
        expect(
          tester.getCenter(find.byTooltip('Remove Shirt')).dx,
          lessThan(tester.getCenter(find.byTooltip('Increase Shirt')).dx),
        );
        await tester.tap(find.byTooltip('Increase Shirt'));
        await tester.pump();
        expect(v, 2);
        expect(find.byTooltip('Decrease Shirt'), findsOneWidget);
      });
    }

    testWidgets('option tiles and cards report a tap once', (tester) async {
      final picked = <String>[];
      await pumpContrast(
        tester,
        Column(
          children: [
            ContrastOptionTile(
              title: 'Standard',
              selected: true,
              onTap: () => picked.add('tile'),
            ),
            ContrastSelectCard(
              title: 'Sam',
              selected: false,
              onTap: () => picked.add('card'),
              onInfo: () => picked.add('info'),
            ),
            ContrastAddOnCard(
              title: 'Gift wrap',
              price: 'USD 4',
              value: false,
              onTap: () => picked.add('extra'),
            ),
            ContrastOptionChip(
              label: 'XL',
              selected: false,
              available: false,
              onTap: () => picked.add('sold out'),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Standard'));
      await tester.tap(find.text('Sam'));
      await tester.tap(find.byTooltip('Details'));
      await tester.tap(find.byType(Checkbox), warnIfMissed: false);
      await tester.tap(find.text('XL'), warnIfMissed: false);
      expect(picked, ['tile', 'card', 'info', 'extra']);
      expect(find.bySemanticsLabel('XL, sold out'), findsOneWidget);
    });

    testWidgets('promo code: empty is inert, applied shows and removes', (
      tester,
    ) async {
      String? code;
      await pumpContrast(
        tester,
        StatefulBuilder(
          builder: (context, set) => ContrastPromoCodeField(
            applied: code,
            appliedSummary: '20% off',
            onApply: (c) => set(() => code = c),
            onRemove: () => set(() => code = null),
          ),
        ),
      );
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(code, isNull);
      await tester.enterText(find.byType(TextField), ' SAVE20 ');
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(code, 'SAVE20');
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byTooltip('Remove code'));
      await tester.pumpAndSettle();
      expect(code, isNull);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('accordion opens in place and says so', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpContrast(
        tester,
        const ContrastAccordion(title: 'Returns', child: Text('30 days')),
      );
      expect(find.text('30 days'), findsNothing);
      await tester.tap(find.text('Returns'));
      await tester.pumpAndSettle();
      expect(find.text('30 days'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Returns')),
        isSemantics(isExpanded: true, isButton: true),
      );
      handle.dispose();
    });

    testWidgets('a removed cart line collapses, then reports once', (
      tester,
    ) async {
      var removed = 0;
      await pumpContrast(
        tester,
        ContrastCartLine(
          title: 'Shirt',
          price: 'USD 48',
          quantity: 1,
          onQuantity: (_) {},
          onRemove: () => removed++,
        ),
      );
      await tester.tap(find.byTooltip('Remove Shirt'));
      await tester.pump();
      await tester.tap(find.byTooltip('Remove Shirt'), warnIfMissed: false);
      expect(removed, 0);
      await tester.pumpAndSettle();
      expect(removed, 1);
      expect(tester.getSize(find.byType(ContrastCartLine)).height, 0);
    });

    testWidgets('nothing animates while a loading screen is idle', (
      tester,
    ) async {
      await pumpContrast(tester, const ContrastSkeleton());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a toast leaves by itself, also with an action', (
      tester,
    ) async {
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Save',
            onPressed: () =>
                ContrastToast.show(context, 'Saved', actionLabel: 'Undo'),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(ContrastMotion.toastWithAction);
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('sheet header forms: back, action and close', (tester) async {
      final log = <String>[];
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Open',
            onPressed: () => ContrastBottomSheet.show<void>(
              context,
              header: ContrastSheetHeader(
                title: 'Filters',
                onBack: () => log.add('back'),
                actionLabel: 'Clear all',
                onAction: () => log.add('clear'),
              ),
              child: const Text('Body'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.tap(find.text('Clear all'));
      expect(log, ['back', 'clear']);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Body'), findsNothing);
    });

    testWidgets('text field shows the error with an icon', (tester) async {
      await pumpContrast(
        tester,
        const ContrastTextField(label: 'Email', error: 'Enter a valid email.'),
      );
      expect(findIcon(ContrastIcons.error), findsOneWidget);
      expect(
        find.bySemanticsLabel('Error: Enter a valid email.'),
        findsOneWidget,
      );
    });

    testWidgets('password field toggles visibility', (tester) async {
      await pumpContrast(
        tester,
        const ContrastTextField(label: 'Password', obscure: true),
      );
      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);
    });

    testWidgets('search field clears', (tester) async {
      final ctrl = TextEditingController(text: 'shoes');
      addTearDown(ctrl.dispose);
      await pumpContrast(tester, ContrastSearchField(controller: ctrl));
      await tester.tap(find.byTooltip('Clear search'));
      expect(ctrl.text, isEmpty);
    });

    testWidgets('quantity stepper respects bounds', (tester) async {
      var v = 1;
      await pumpContrast(
        tester,
        StatefulBuilder(
          builder: (context, set) => ContrastQuantityStepper(
            value: v,
            min: 1,
            max: 2,
            semanticLabel: 'Quantity',
            onChanged: (n) => set(() => v = n),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Decrease Quantity'));
      expect(v, 1);
      await tester.tap(find.byTooltip('Increase Quantity'));
      await tester.pump();
      expect(v, 2);
      await tester.tap(find.byTooltip('Increase Quantity'));
      expect(v, 2);
    });

    testWidgets('radio group and segmented control report values', (
      tester,
    ) async {
      String? radio;
      int? seg;
      await pumpContrast(
        tester,
        Column(
          children: [
            ContrastRadioGroup<String>(
              value: 'a',
              onChanged: (v) => radio = v,
              options: const [
                ContrastOption(value: 'a', label: 'Alpha'),
                ContrastOption(value: 'b', label: 'Beta'),
              ],
            ),
            ContrastSegmentedControl<int>(
              selected: 0,
              onChanged: (v) => seg = v,
              segments: const [
                ContrastOption(value: 0, label: 'One'),
                ContrastOption(value: 1, label: 'Two'),
              ],
            ),
          ],
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.tap(find.text('Two'));
      expect(radio, 'b');
      expect(seg, 1);
    });

    testWidgets('toast shows a status icon and words', (tester) async {
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Save',
            onPressed: () => ContrastToast.show(
              context,
              'Saved',
              status: ContrastStatus.success,
              actionLabel: 'Undo',
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(findIcon(ContrastIcons.success), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.bySemanticsLabel('Success: Saved'), findsOneWidget);
    });

    testWidgets('destructive dialog resolves true on confirm', (tester) async {
      bool? result;
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Remove',
            onPressed: () async => result = await ContrastDialog.destructive(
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
      expect(findIcon(ContrastIcons.warning), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('dialog resolves false on cancel', (tester) async {
      bool? result;
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Open',
            onPressed: () async => result = await ContrastDialog.confirm(
              context,
              title: 'Leave?',
              message: 'Changes are kept as a draft.',
              confirmLabel: 'Leave',
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('bottom sheet opens and closes', (tester) async {
      await pumpContrast(
        tester,
        Builder(
          builder: (context) => ContrastButton(
            label: 'Sort',
            onPressed: () => ContrastBottomSheet.show<void>(
              context,
              title: 'Sort by',
              child: const Text('Newest'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Newest'), findsNothing);
    });

    testWidgets('menu opens and runs an item', (tester) async {
      var edited = false;
      await pumpContrast(
        tester,
        ContrastMenu(
          items: [
            ContrastMenuItem(label: 'Edit', onSelected: () => edited = true),
          ],
        ),
      );
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      expect(edited, isTrue);
    });

    testWidgets('pagination disables at the ends', (tester) async {
      var page = 1;
      await pumpContrast(
        tester,
        ContrastPagination(
          page: 1,
          pageCount: 3,
          onPageChanged: (p) => page = p,
        ),
      );
      await tester.tap(find.byTooltip('Previous page'));
      expect(page, 1);
      await tester.tap(find.byTooltip('Next page'));
      expect(page, 2);
      expect(find.text('Page 1 of 3'), findsOneWidget);
    });

    testWidgets('status is never colour alone', (tester) async {
      await pumpContrast(
        tester,
        const Column(
          children: [
            ContrastNotice(
              status: ContrastStatus.warning,
              message: 'Low stock',
            ),
            ContrastTag(label: 'Late', status: ContrastStatus.error),
          ],
        ),
      );
      expect(findIcon(ContrastIcons.warning), findsOneWidget);
      expect(findIcon(ContrastIcons.error), findsOneWidget);
      expect(find.bySemanticsLabel('Error: Late'), findsOneWidget);
    });

    for (final dir in directions) {
      testWidgets('section header action ends at the page edge · ${dir.name}', (
        tester,
      ) async {
        await pumpContrast(
          tester,
          ContrastSectionHeader(
            title: 'Popular now',
            actionLabel: 'See all',
            onAction: () {},
          ),
          direction: dir,
        );
        // Measure the drawn glyphs: the text box can be wider than its words.
        final label = tester.renderObject<RenderParagraph>(
          find.text('See all'),
        );
        final glyphs = label
            .getBoxesForSelection(
              const TextSelection(baseOffset: 0, extentOffset: 7),
            )
            .single
            .toRect()
            .shift(label.localToGlobal(Offset.zero));
        final header = tester.getRect(find.byType(ContrastSectionHeader));
        if (dir == TextDirection.ltr) {
          expect(glyphs.right, moreOrLessEquals(header.right, epsilon: 1));
        } else {
          expect(glyphs.left, moreOrLessEquals(header.left, epsilon: 1));
        }
      });
    }

    testWidgets('avatar initials', (tester) async {
      expect(ContrastAvatar.initialsOf('sam  rivera lee'), 'SR');
      expect(ContrastAvatar.initialsOf('Ada'), 'A');
    });
  });
}
