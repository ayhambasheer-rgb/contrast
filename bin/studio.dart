// Contrast Studio: the Contrast design system in your brand.
//
//   dart run contrast:studio
//
// Runs on this computer only, with the Dart that comes with Flutter: no other
// packages and no account. Imports by relative path, like bin/check.dart.

import 'dart:io';

// ignore: avoid_relative_lib_imports
import '../lib/src/studio/cli.dart';

Future<void> main(List<String> args) async {
  exitCode = await runStudio(args);
}
