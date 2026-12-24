import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The text scales every component is checked at.
const textScales = [1.0, 2.0];

/// Both reading directions.
const directions = [TextDirection.ltr, TextDirection.rtl];

/// Pumps [child] inside a Contrast app on a 393 × 852 phone.
Future<void> pumpContrast(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  ContrastTheme? theme,
  Size size = const Size(393, 852),
  bool scroll = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ContrastTheme.material(theme),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: Scaffold(
        body: scroll
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(ContrastSpace.lg),
                child: child,
              )
            : child,
      ),
    ),
  );
  await tester.pump(ContrastMotion.slow);
}

/// Finds the [ContrastIcon]s drawing [icon].
Finder findIcon(ContrastIconData icon) => find.byWidgetPredicate(
  (w) => w is ContrastIcon && identical(w.icon, icon),
  description: 'ContrastIcon($icon)',
);
