// Tests for the guardrail checker (`dart run contrast:check`): every rule
// has a bad fixture that must be reported and a good fixture (the Contrast
// way) that must not.

import 'dart:convert';
import 'dart:io';

import 'package:contrast/src/check/checker.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rule ids found in [code], wrapped in a widget build so fixtures read
/// like real code.
List<String> ids(String code) =>
    checkSource(code, path: 'f.dart').map((f) => f.rule.id).toList();

/// (bad, good) fixtures per rule id.
const fixtures = <String, (String, String)>{
  'material-icon': (
    'final a = Icon(Icons.close);',
    'final a = ContrastIcon(ContrastIcons.close, size: ContrastSize.iconSm);',
  ),
  'hue-color': (
    'final a = Text("x", style: TextStyle(color: Colors.red));\n'
        'final b = Color(0xFF0057FF);',
    'final a = ContrastNotice(status: ContrastStatus.error, message: "Fix");\n'
        'final b = context.colors.textPrimary;',
  ),
  'raw-color': (
    'final a = Colors.grey; final b = Color(0xFF666666);',
    'final a = context.colors.textSecondary; final b = Colors.transparent;',
  ),
  'palette-in-ui': (
    'final a = ContrastPalette.grey500;',
    'final a = context.colors.borderStrong;',
  ),
  'raw-radius': (
    'final a = BorderRadius.circular(8); final b = Radius.circular(12);\n'
        'final c = StadiumBorder();',
    'final a = ContrastRadius.cardAll; final c = ContrastShape.pill;',
  ),
  'non-directional': (
    'final a = EdgeInsets.only(left: ContrastSpace.lg);\n'
        'final b = Alignment.centerLeft;\n'
        'final c = Positioned(right: 0, child: x);\n'
        'final d = TextAlign.left;',
    'final a = EdgeInsetsDirectional.only(start: ContrastSpace.lg);\n'
        'final b = AlignmentDirectional.centerStart;\n'
        'final c = PositionedDirectional(end: 0, child: x);\n'
        'final d = TextAlign.start;\n'
        'final e = EdgeInsets.only(top: ContrastSpace.sm);',
  ),
  'hard-coded-direction': (
    'final a = Directionality(textDirection: TextDirection.rtl, child: x);',
    'final rtl = Directionality.of(context) == TextDirection.rtl;',
  ),
  'raw-font': (
    'final a = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);',
    'final a = context.type.titleMedium.emphasized;',
  ),
  'raw-spacing': (
    'final a = EdgeInsets.all(16); final b = SizedBox(height: 24);',
    'final a = EdgeInsets.all(ContrastSpace.lg); final b = ContrastSpace.gapXl;'
        '\nfinal c = SizedBox(width: 200, height: 120);'
        '\nfinal d = SizedBox(height: 0);',
  ),
  'off-scale-spacing': (
    'final a = EdgeInsets.symmetric(horizontal: 10, vertical: 6);\n'
        'final b = SizedBox(width: 20);',
    'final a = EdgeInsets.symmetric(horizontal: ContrastSpace.md);',
  ),
  'raw-gesture': (
    'final a = GestureDetector(onTap: go, child: Text("Open"));\n'
        'final b = InkWell(onTap: go, child: x);',
    'final a = ContrastTappable(onTap: go, semanticLabel: "Open", child: x);\n'
        'final b = Semantics(button: true, label: "Open",\n'
        '  child: GestureDetector(onTap: go, child: x));',
  ),
  'fixed-text-height': (
    'final a = Container(height: 40, child: Text("Label"));',
    'final a = ConstrainedBox(constraints: BoxConstraints(minHeight: '
        'ContrastSize.minTouch), child: Text("Label"));\n'
        'final b = SizedBox(height: 40, child: Row(children: [Text("x")]));',
  ),
  'multiple-primary': (
    '''
class A extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(children: [
    ContrastButton(label: 'Save', onPressed: save),
    ContrastButton(label: 'Publish', onPressed: publish),
  ]);
}''',
    '''
class A extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      ContrastButton(label: 'Save', onPressed: save),
      ContrastButton(
        label: 'Cancel',
        variant: ContrastButtonVariant.secondary,
        onPressed: cancel,
      ),
    ]);
  }
}''',
  ),
  'material-icon-button': (
    'final a = IconButton(onPressed: go, icon: x);',
    'final a = ContrastIconButton(icon: ContrastIcons.close, '
        'semanticLabel: "Close", onPressed: go);',
  ),
  'raw-duration': (
    'final a = Duration(milliseconds: 250);',
    'final a = ContrastMotion.of(context, ContrastMotion.normal);\n'
        'final b = Duration(seconds: 30); // a timeout, not motion',
  ),
  'raw-curve': (
    'final a = Curves.easeInOut;',
    'final a = ContrastMotion.standard;',
  ),
  'material-nav': (
    'final a = BottomNavigationBar(items: items);\n'
        'final b = NavigationBar(destinations: d);',
    'final a = ContrastBottomNav(destinations: d, selectedIndex: 0, '
        'onSelected: go);',
  ),
  'material-segmented': (
    'final a = TabBar(tabs: t); final b = SegmentedButton(segments: s);',
    'final a = ContrastSegmentedControl(segments: s, selected: 0, '
        'onChanged: go);\nfinal b = ContrastTabBar(tabs: t);',
  ),
  'material-widget': (
    'final a = ElevatedButton(onPressed: go, child: x);\n'
        'final b = AlertDialog(title: x); final c = Card(child: x);',
    'final a = ContrastButton(label: "Go", onPressed: go);\n'
        'final c = ContrastCard(child: x);',
  ),
};

void main() {
  test('every rule has a fixture', () {
    expect(fixtures.keys.toSet(), checkRules.map((r) => r.id).toSet());
  });

  group('rules', () {
    for (final e in fixtures.entries) {
      test('${e.key}: bad is reported', () {
        expect(ids(e.value.$1), contains(e.key));
      });
      test('${e.key}: good passes', () {
        expect(ids(e.value.$2), isNot(contains(e.key)));
      });
    }
  });

  group('details', () {
    test('findings carry line, column, severity and a fix', () {
      final f = checkSource(
        'void a() {}\n  final x = Icon(Icons.close);\n',
        path: 'lib/a.dart',
      );
      expect(f, hasLength(2));
      expect(f.first.line, 2);
      expect(f.first.column, 13);
      expect(f.first.severity, Severity.error);
      expect(f.first.fix, contains('ContrastIcon'));
      expect(f.first.toString(), startsWith('lib/a.dart:2:13 error'));
    });

    test('off-scale spacing suggests the nearest token', () {
      final f = checkSource('final a = EdgeInsets.all(10);');
      expect(f.single.rule.id, 'off-scale-spacing');
      expect(f.single.fix, contains('ContrastSpace.sm (8)'));
    });

    test('a hue in Color(0x…) is an error, a grey a warning', () {
      final f = checkSource(
        'final a = Color(0xFFE53935);\nfinal b = Color(0xFF777777);',
      );
      expect(f.map((x) => x.rule.id), ['hue-color', 'raw-color']);
    });

    test('comments and strings are ignored', () {
      expect(
        ids('''
// Icon(Icons.close) in a comment
/* Colors.red */
final a = 'Icons.close and BorderRadius.circular(8)';
final b = """EdgeInsets.only(left: 4)""";
final c = r'Duration(milliseconds: 5)';
final d = 'nested \${ContrastFormat.isolate('x')} Colors.red';
'''),
        isEmpty,
      );
    });

    test('code inside string interpolation is checked', () {
      expect(ids(r"final a = 'x ${Colors.red}';"), ['hue-color']);
    });

    test('contrast-ignore on the line or the line above', () {
      expect(
        ids('''
final a = Icon(Icons.close); // contrast-ignore: material-icon
// contrast-ignore: hue-color — brand moment
final b = Colors.blue;
final c = Colors.green; // contrast-ignore: material-icon
'''),
        ['hue-color'],
      );
    });

    test('contrast-ignore without ids silences the line', () {
      expect(ids('final a = Icon(Icons.close); // contrast-ignore'), isEmpty);
    });

    test('contrast-ignore-file silences listed rules in the file', () {
      expect(
        ids('''
// contrast-ignore-file: material-icon, raw-curve — legacy screen
final a = Icon(Icons.close);
final b = Curves.ease;
final c = Colors.red;
'''),
        ['hue-color'],
      );
    });

    test('multi-line arguments are scanned', () {
      expect(
        ids('''
final a = EdgeInsets.only(
  top: ContrastSpace.sm,
  left: ContrastSpace.lg,
);'''),
        ['non-directional'],
      );
    });

    test('inner named arguments do not leak to the outer call', () {
      // `left:` belongs to the inner Positioned, which is reported once;
      // the outer EdgeInsets.only has no left/right of its own.
      expect(
        ids(
          'final a = Padding(padding: EdgeInsets.only(top: 0), '
          'child: Positioned(left: 0, child: x));',
        ),
        ['non-directional'],
      );
    });

    test('Contrast components are not mistaken for Material ones', () {
      expect(
        ids('''
final a = ContrastCard(child: ContrastListTile(title: 'x'));
final b = ContrastSwitch(value: true, onChanged: go);
final c = ContrastBottomNav(destinations: d, selectedIndex: 0, onSelected: go);
final d = ContrastTabBar(tabs: t);
final e = ContrastIcon(ContrastIcons.home);
final f = ContrastIconButton(icon: ContrastIcons.close, semanticLabel: 'x', onPressed: go);
'''),
        isEmpty,
      );
    });
  });

  group('cli', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('contrast_check'));
    tearDown(() => dir.deleteSync(recursive: true));

    (int, String) run(List<String> args) {
      final out = _Sink(); // ignore: close_sinks
      final code = runCheck(args, out: out, err: out);
      return (code, out.text);
    }

    test('exit 1 on errors, 0 when clean, warnings do not fail', () {
      final bad = File('${dir.path}/bad.dart')
        ..writeAsStringSync('final a = Icon(Icons.close);');
      final warn = File('${dir.path}/warn.dart')
        ..writeAsStringSync('final a = Curves.ease;');
      final good = File('${dir.path}/good.dart')
        ..writeAsStringSync('final a = ContrastMotion.standard;');
      expect(run([bad.path]).$1, 1);
      expect(run([warn.path]).$1, 0);
      expect(run(['--fatal-warnings', warn.path]).$1, 1);
      expect(run([good.path]).$1, 0);
      expect(run([good.path]).$2, contains('no issues'));
    });

    test('--json lists findings', () {
      File(
        '${dir.path}/a.dart',
      ).writeAsStringSync('final a = Colors.red;\nfinal b = Curves.ease;');
      final (code, text) = run(['--json', dir.path]);
      expect(code, 1);
      final list = (jsonDecode(text) as List<Object?>)
          .cast<Map<String, Object?>>();
      expect(list.map((e) => e['rule']), ['hue-color', 'raw-curve']);
      expect(list.first['severity'], 'error');
      expect(list.first['line'], 1);
      expect(list.first['fix'], isNotEmpty);
    });

    test('--no-warnings hides warnings', () {
      File('${dir.path}/a.dart').writeAsStringSync('final a = Curves.ease;');
      expect(run(['--no-warnings', dir.path]).$2, contains('no issues'));
    });

    test('generated files and build output are skipped', () {
      File('${dir.path}/a.g.dart').writeAsStringSync('final a = Colors.red;');
      Directory('${dir.path}/build').createSync();
      File(
        '${dir.path}/build/b.dart',
      ).writeAsStringSync('final a = Colors.red;');
      expect(run([dir.path]).$1, 0);
    });

    test('--list-rules prints every rule; bad usage exits 64', () {
      final text = run(['--list-rules']).$2;
      for (final r in checkRules) {
        expect(text, contains(r.id));
      }
      expect(run(['--nope']).$1, 64);
      expect(run(['${dir.path}/missing']).$1, 64);
    });

    test('the bad-screen fixture trips every rule', () {
      final f = checkSource(
        File('test/fixtures/bad_screen.dart').readAsStringSync(),
      );
      expect(
        f.map((x) => x.rule.id).toSet(),
        checkRules.map((r) => r.id).toSet(),
      );
    });

    test('Contrast itself passes clean', () {
      expect(run(['lib']).$1, 0, reason: run(['lib']).$2);
    });
  });
}

class _Sink implements IOSink {
  final StringBuffer _b = StringBuffer();
  String get text => _b.toString();

  @override
  Encoding encoding = utf8;

  @override
  void write(Object? object) => _b.write(object);

  @override
  void writeln([Object? object = '']) => _b.writeln(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) =>
      _b.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _b.writeCharCode(charCode);

  @override
  void add(List<int> data) => _b.write(utf8.decode(data));

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> get done async {}

  @override
  Future<void> flush() async {}
}
