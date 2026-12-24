// Contrast guardrail checker CLI.
//
//   dart run contrast:check [--json] [--fatal-warnings] [paths...]
//
// Imports the checker by relative path (it uses only dart:io/dart:convert),
// so `dart <pub-cache>/contrast/bin/check.dart` also runs without resolving
// packages — the Claude Code hook relies on that for speed.

import 'dart:io';

// ignore: avoid_relative_lib_imports
import '../lib/src/check/checker.dart';

void main(List<String> args) {
  exitCode = runCheck(args);
}
