import 'dart:async';

import 'package:contrast/contrast.dart';
import 'package:contrast_starter/data/orders_repository.dart';
import 'package:contrast_starter/main.dart';
import 'package:contrast_starter/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeOrders implements OrdersRepository {
  _FakeOrders(this.result);

  /// A list, an [OrdersException], or a Completer that never completes.
  Object result;
  int calls = 0;

  @override
  Future<List<Order>> load() {
    calls++;
    final r = result;
    if (r is OrdersException) return Future.error(r);
    if (r is Completer<List<Order>>) return r.future;
    return Future.value(r as List<Order>);
  }
}

final _orders = [
  Order(title: 'Desk lamp', total: 120, date: DateTime(2027, 1, 5), open: true),
];

Future<void> _pumpOrders(
  WidgetTester tester,
  OrdersRepository repo, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: ContrastTheme.material(ContrastTheme.light),
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: OrdersScreen(repository: repo),
    ),
  );
  await tester.pump();
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final scale in const [1.0, 2.0]) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'app renders · ${locale.languageCode} · ${scale}x · ${brightness.name}',
          (tester) async {
            tester.view.physicalSize = const Size(1080, 2400);
            tester.view.devicePixelRatio = 3;
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            tester.platformDispatcher.platformBrightnessTestValue = brightness;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);

            await tester.pumpWidget(
              StarterApp(orders: _FakeOrders(_orders), locale: locale),
            );
            await tester.pump(ContrastMotion.slow);
            expect(find.text('Explore'), findsWidgets);

            // The island writes only the current tab's label; the others are
            // found by the name they give to screen readers.
            for (final tab in const ['Orders', 'Account', 'Home']) {
              await tester.tap(
                find.descendant(
                  of: find.byType(ContrastBottomNav),
                  matching: find.bySemanticsLabel(tab),
                ),
              );
              await tester.pump(ContrastMotion.slow);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('orders: loading shows skeletons', (tester) async {
    await _pumpOrders(tester, _FakeOrders(Completer<List<Order>>()));
    expect(find.byType(ContrastSkeleton), findsWidgets);
  });

  testWidgets('orders: empty tells the next step', (tester) async {
    await _pumpOrders(tester, _FakeOrders(<Order>[]));
    expect(find.text('No orders yet'), findsOneWidget);
  });

  testWidgets('orders: error retries', (tester) async {
    final repo = _FakeOrders(const OrdersException(OrdersFailure.server));
    await _pumpOrders(tester, repo, locale: const Locale('ar'));
    expect(find.text('We could not load your orders'), findsOneWidget);
    repo.result = _orders;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(repo.calls, 2);
    expect(find.text('Desk lamp'), findsOneWidget);
  });

  testWidgets('orders: offline offers retry', (tester) async {
    await _pumpOrders(
      tester,
      _FakeOrders(const OrdersException(OrdersFailure.offline)),
    );
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('orders: filter to nothing, then clear', (tester) async {
    await _pumpOrders(tester, _FakeOrders(_orders));
    await tester.enterText(find.byType(EditableText), 'zzz');
    await tester.pump();
    expect(find.text('No orders found'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.text('Desk lamp'), findsOneWidget);
  });
}
