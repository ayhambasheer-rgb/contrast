import 'dart:io';

import 'package:contrast_gallery/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bundled guidelines match docs/GUIDELINES.md', () {
    final source = File('../docs/GUIDELINES.md').readAsStringSync();
    final copy = File('assets/GUIDELINES.md').readAsStringSync();
    expect(
      copy,
      source,
      reason:
          'Run example/tool/sync_guidelines.sh after editing the guidelines.',
    );
  });

  for (final dark in [false, true]) {
    for (final rtl in [false, true]) {
      testWidgets('gallery pages build · dark=$dark rtl=$rtl', (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(GalleryApp(initialDark: dark, initialRtl: rtl));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        for (final label in [
          'Components',
          'Patterns',
          'Guidelines',
          'Foundations',
        ]) {
          await tester.tap(find.text(label).last);
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: label);
        }
      });
    }
  }
}
