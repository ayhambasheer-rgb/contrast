import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:contrast/contrast.dart';
import 'package:contrast/src/check/checker.dart';
import 'package:contrast/src/studio/brand.dart' as studio;
import 'package:contrast/src/studio/cli.dart';
import 'package:contrast/src/studio/color.dart';
import 'package:contrast/src/studio/extract.dart';
import 'package:contrast/src/studio/generate.dart';
import 'package:contrast/src/studio/server.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'studio_sample/brand.dart';
import 'studio_sample/preview.dart';

const _home = 'lib/src/studio';
final Map<String, Object?> _tokens = readTokens(Directory(_home));
String _template(String n) =>
    File('$_home/templates/$n.txt').readAsStringSync();

/// The brand behind test/studio_sample: the generator's output, kept in the
/// repository so that the analyzer and these tests compile it.
final _sample = studio.Brand.fromJson(const {
  'name': "Nour's \$hop",
  'accent': '#F4A261',
  'accentUse': 'action',
  'neutral': 'warm',
  'font': 'Inter',
  'arabicFont': 'Cairo',
  'github': {'target': 'existing', 'branch': 'design-system/nour'},
});

/// Code without layout: line breaks and trailing commas are the formatter's.
String _plain(String s) => s
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAllMapped(RegExp(r',([)\]}])'), (m) => m[1]!);

Directory _project([String extra = '']) {
  final d = Directory.systemTemp.createTempSync('studio');
  addTearDown(() => d.deleteSync(recursive: true));
  File('${d.path}/pubspec.yaml').writeAsStringSync('''
name: nour_market
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

flutter:
  uses-material-design: true
$extra''');
  return d;
}

Future<Map<int, List<int>>> _fakeFont(String family, String _) async => {
  for (final w in fontWeights) w: utf8.encode('$family $w'),
};

/// flutter_test answers every request with an error; these tests talk to real
/// servers on this computer.
void _realNetwork() {
  final old = HttpOverrides.current;
  HttpOverrides.global = null;
  addTearDown(() => HttpOverrides.global = old);
}

void main() {
  group('colour', () {
    test('the Studio measures like Contrast does', () {
      for (final (f, b) in [
        ('#F4A261', '#FFFFFF'),
        ('#0A7C66', '#F5F5F5'),
        ('#000000', '#FFFFFF'),
      ]) {
        final a = Rgb.tryHex(f)!, c = Rgb.tryHex(b)!;
        final real = ContrastPair(
          '',
          Color.fromARGB(255, a.r, a.g, a.b),
          Color.fromARGB(255, c.r, c.g, c.b),
          1,
        ).ratio;
        expect(a.contrast(c), closeTo(real, 0.01));
      }
    });

    test('reads the ways CSS writes a colour', () {
      expect(Rgb.tryCss('#0a6')!.hex, '#00AA66');
      expect(Rgb.tryCss('rgb(10 124 102 / 90%)')!.hex, '#0A7C66');
      expect(Rgb.tryCss('hsl(168, 85%, 26%)')!.hex, '#0A7B64');
      expect(Rgb.tryCss('oklch(0 0 0)')!.hex, '#000000');
      expect(Rgb.tryCss('rgba(0,0,0,.2)'), isNull);
      expect(Rgb.tryCss('var(--x)'), isNull);
    });

    test('a colour survives the trip through OKLCH', () {
      for (final h in ['#F4A261', '#0A7C66', '#1D4ED8', '#FFFFFF', '#000000']) {
        expect(Oklch.of(Rgb.tryHex(h)!).toRgb().hex, h);
      }
    });
  });

  group('brand', () {
    test('the Studio starts from Contrast’s real roles', () {
      final r = studio.ResolvedBrand(const studio.Brand(), _tokens);
      for (final (map, theme) in [
        (r.light, ContrastColors.light),
        (r.dark, ContrastColors.dark),
      ]) {
        String hex(Color c) =>
            '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
        expect(map['canvas'], hex(theme.canvas));
        expect(map['surface'], hex(theme.surface));
        expect(map['textSecondary'], hex(theme.textSecondary));
        expect(map['borderStrong'], hex(theme.borderStrong));
        expect(map['surfaceSelected'], hex(theme.surfaceSelected));
      }
      expect(r.changedLight, isEmpty);
      expect(r.changedDark, isEmpty);
      expect(r.checks.every((c) => c.passes), isTrue);
    });

    test('any brand colour stays readable, in every combination', () {
      for (var i = 0; i < 4096; i += 37) {
        final hex = '#${i.toRadixString(16).padLeft(3, '0')}';
        for (final tone in studio.NeutralTone.values) {
          final r = studio.ResolvedBrand(
            studio.Brand(
              accent: Rgb.tryHex(hex),
              accentUse: studio.AccentUse.action,
              neutral: tone,
            ),
            _tokens,
          );
          expect(
            [
              for (final c in r.checks)
                if (!c.passes) '${c.name} ${c.ratio}',
            ],
            isEmpty,
            reason: '$hex ${tone.name}',
          );
        }
      }
    });

    test('keeps the brand colour exact and says what it changed', () {
      final r = studio.ResolvedBrand(_sample, _tokens);
      expect(r.accentLight!.hex, '#F4A261');
      expect(r.light['action'], isNot('#F4A261'));
      expect(r.notes.single, contains('main button'));
    });

    test('status, selection and focus never take the brand colour', () {
      final r = studio.ResolvedBrand(_sample, _tokens);
      for (final role in ['status', 'selected', 'borderSelected', 'focus']) {
        expect(r.changedLight, isNot(contains(role)));
        expect(r.changedDark, isNot(contains(role)));
      }
    });

    test('unsafe values are cleaned before they reach code or git', () {
      final b = studio.Brand.fromJson(const {
        'name': 'A\nB',
        'accent': 'red; }',
        'font': "Inter'); evil(",
        'logo': '../../etc/passwd',
        'github': {
          'branch': '--upload-pack=x ../y',
          'repo': r'me/a b;$(rm)',
          'target': 'elsewhere',
          'visibility': 'PUBLIC',
        },
      });
      expect(b.name, 'AB');
      expect(b.accent, isNull);
      expect(b.font, 'Inter evil');
      expect(b.logo, 'etc/passwd');
      expect(b.github.branch, isNot(startsWith('-')));
      expect(b.github.branch, isNot(contains('..')));
      expect(b.github.repo, 'me/abrm');
      expect(b.github.target, 'local');
      expect(b.github.visibility, 'private');
      expect(studio.Brand.fromJson(b.toJson()).encode(), b.encode());
    });
  });

  group('generate', () {
    test('the sample in this repository is what the Studio writes', () {
      final r = studio.ResolvedBrand(_sample, _tokens);
      expect(
        _plain(File('test/studio_sample/brand.dart').readAsStringSync()),
        _plain(brandDart(_sample, r)),
      );
      expect(
        _plain(File('test/studio_sample/preview.dart').readAsStringSync()),
        _plain(_template('preview.dart')),
      );
    });

    test('writes a whole design system, twice without piling up', () async {
      final root = _project();
      final draft = sessionDir(root)..createSync(recursive: true);
      File('${draft.path}/logo.png').writeAsBytesSync([0x89, 0x50, 1]);
      Future<GenerateResult> run(Directory? draft) => generate(
        root: root,
        brand: _sample.merge(const {
          'logo': 'assets/brand/logo.png',
          'logoOnDark': 'tint',
        }),
        tokens: _tokens,
        template: _template,
        draft: draft,
        fonts: _fakeFont,
      );
      final first = await run(draft);
      for (final f in first.files) {
        expect(File('${root.path}/$f').existsSync(), isTrue, reason: f);
      }
      final yaml = File('${root.path}/pubspec.yaml').readAsStringSync();
      expect('- assets/brand/logo.png'.allMatches(yaml), hasLength(1));
      expect('- family: Inter'.allMatches(yaml), hasLength(1));
      expect(yaml, contains('uses-material-design: true'));
      expect(
        File('${root.path}/lib/design_system/brand.dart').readAsStringSync(),
        contains("Image.asset('assets/brand/logo.png'"),
      );
      final test = File(
        '${root.path}/test/design_system_test.dart',
      ).readAsStringSync();
      expect(test, contains("import 'package:nour_market/design_system/"));
      expect(test, isNot(contains('@@')));
      expect(first.todo.single, contains('Brand.lightTheme'));
      jsonDecode(File('${root.path}/design/tokens.json').readAsStringSync());

      await run(null);
      expect(File('${root.path}/pubspec.yaml').readAsStringSync(), yaml);
    });

    test('a font that cannot be fetched is said, not hidden', () async {
      final root = _project();
      final r = await generate(
        root: root,
        brand: _sample,
        tokens: _tokens,
        template: _template,
        fonts: (f, _) async => throw StudioException('No $f.'),
      );
      expect(r.notes, contains(startsWith('No Inter.')));
      expect(
        File('${root.path}/lib/design_system/brand.dart').readAsStringSync(),
        isNot(contains('Inter')),
      );
      // The wish stays in the brand file, for the next run.
      expect(
        File('${root.path}/design/brand.json').readAsStringSync(),
        contains('Inter'),
      );
    });

    test('pubspec: fits into lists that are there, leaves the rest', () {
      final e =
          PubspecEditor('''
name: a
flutter:
  assets:
  - one.png
  fonts:
    - family: Old
      fonts:
        - asset: old.ttf

dev_dependencies:
  x: 1
''')
            ..addAsset('assets/brand/logo.png')
            ..addFont('Inter', {400: 'i.ttf'});
      expect('$e', '''
name: a
flutter:
  assets:
  - one.png
  - assets/brand/logo.png
  fonts:
    - family: Old
      fonts:
        - asset: old.ttf
    - family: Inter
      fonts:
        - asset: i.ttf
          weight: 400

dev_dependencies:
  x: 1
''');
      final odd = PubspecEditor('name: a\nflutter: {assets: [a.png]}\n')
        ..addAsset('b.png');
      expect('$odd', 'name: a\nflutter: {assets: [a.png]}\n');
      expect(odd.manual.single, contains('b.png'));
      final none = PubspecEditor('name: a\n')..addAsset('b.png');
      expect('$none', contains('flutter:\n  assets:\n    - b.png'));
    });

    testWidgets('the sample preview runs, in both themes and directions', (
      tester,
    ) async {
      await tester.pumpWidget(const DesignSystemPreview());
      await tester.pumpAndSettle();
      expect(find.byType(BrandLogo), findsOneWidget);
      for (final tab in ['Components', 'Screens']) {
        await tester.tap(find.bySemanticsLabel(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byTooltip('Switch theme'));
      await tester.tap(find.byTooltip('Switch reading direction'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final t in [Brand.light, Brand.dark]) {
        for (final p in t.colors.pairs) {
          expect(p.ratio, greaterThanOrEqualTo(p.minimum), reason: p.name);
        }
      }
    });

    test('what it writes passes the guardrail checker', () {
      expect(runCheck(['--fatal-warnings', 'test/studio_sample']), 0);
    });
  });

  group('extract', () {
    test('a website: theme colour first, name, font and logo', () async {
      _realNetwork();
      final site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => site.close(force: true));
      unawaited(
        site.forEach((r) {
          final css = r.uri.path == '/s.css';
          r.response.headers.contentType = css
              ? ContentType('text', 'css')
              : ContentType.html;
          r.response.write(
            css
                ? ':root{--primary:#0A7C66}body{font-family:Manrope,sans-serif;color:#111}'
                      '.a{background:#F4A261}.b{color:#F4A261}'
                : '<title>Home | Nour &amp; Co</title><meta name="theme-color" content="#0A7C66">'
                      '<link rel="stylesheet" href="s.css"><img class=logo src="/l.svg">',
          );
          unawaited(r.response.close());
        }),
      );
      final f = (await fromWebsite('http://127.0.0.1:${site.port}')).toJson();
      expect(f['names'], ['Nour & Co']);
      expect((f['colors']! as List).first, containsPair('hex', '#0A7C66'));
      expect(f['colors'], hasLength(2));
      expect(f['fonts'], ['Manrope']);
      expect((f['logos']! as List).single, endsWith('/l.svg'));
    });

    test('an address that is not one says what to do', () {
      expect(fromWebsite('not a site'), throwsA(isA<StudioException>()));
      expect(
        fromWebsite('file:///etc/passwd'),
        throwsA(isA<StudioException>()),
      );
    });

    test('a project: seed colour, font, logo, and not its build folder', () {
      final root = _project();
      void put(String path, String s) => File('${root.path}/$path')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(s);
      put('lib/main.dart', '''
final t = ThemeData(seedColor: Color(0xFF1D4ED8), fontFamily: 'Poppins');
final x = GoogleFonts.playfairDisplay();''');
      put('build/x.dart', 'final c = (seedColor: Color(0xFFFF0000));');
      put('assets/app_logo.png', 'x');
      final f = fromProject(root).toJson();
      expect(f['names'], ['Nour market']);
      expect((f['colors']! as List).single, containsPair('hex', '#1D4ED8'));
      expect(f['fonts'], ['Poppins', 'Playfair Display']);
      expect(f['logos'], ['assets/app_logo.png']);
    });
  });

  group('server', () {
    late StudioServer s;
    late Directory root;
    late HttpClient client;

    setUp(() async {
      _realNetwork();
      client = HttpClient();
      root = _project();
      s = StudioServer(
        root: root,
        tokens: _tokens,
        web: Directory('$_home/web'),
      );
      await s.start();
    });
    tearDown(() => s.stop());

    Future<(int, String)> call(
      String method,
      String path, {
      Object? body,
      String? token,
      String? host,
    }) async {
      final r = await client.open(method, '127.0.0.1', s.port, path);
      if (token != '') r.headers.set('x-studio-token', token ?? s.token);
      if (host != null) r.headers.set('host', host);
      if (body != null) r.add(utf8.encode(jsonEncode(body)));
      final res = await r.close();
      return (res.statusCode, await utf8.decodeStream(res));
    }

    test('only this computer, this page and this token get in', () async {
      expect((await call('GET', '/')).$1, 200);
      expect((await call('GET', '/app.js')).$1, 200);
      expect((await call('GET', '/api/state', token: '')).$1, 403);
      expect((await call('GET', '/api/state', token: 'guess')).$1, 403);
      expect((await call('GET', '/api/state', host: 'evil.test')).$1, 403);
      expect((await call('GET', '/api/state')).$1, 200);
      for (final p in [
        '/../cli.dart',
        '/%2e%2e/cli.dart',
        '/..%2fcli.dart',
        '/.hidden.js',
      ]) {
        expect((await call('GET', p)).$1, 404, reason: p);
      }
      final (code, _) = await call(
        'POST',
        '/api/image',
        body: {'from': '../../../etc/hosts'},
      );
      expect(code, 422);
    });

    test('a whole session: edit, generate, wait, progress, finish', () async {
      final seen = <Map<String, Object?>>[];
      final open = await client.openUrl(
        'GET',
        Uri.parse('http://127.0.0.1:${s.port}/api/events?t=${s.token}'),
      );
      final events = (await open.close())
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .where((l) => l.startsWith('data: '))
          .listen(
            (l) => seen.add(jsonDecode(l.substring(6)) as Map<String, Object?>),
          );
      final waiting = call('GET', '/api/wait');
      var answered = false;
      unawaited(waiting.then((_) => answered = true));

      await call('POST', '/api/brand', body: {'name': 'سوق نور'});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(answered, isFalse);
      await call(
        'POST',
        '/api/generate',
        body: {
          'github': {'branch': 'design-system/nour'},
        },
      );
      final (_, plan) = await waiting;
      expect(plan, contains('design-system/nour'));
      for (final state in ['doing', 'done']) {
        await call(
          'POST',
          '/api/progress',
          body: {'text': 'Branch', 'state': state},
        );
      }
      await call('POST', '/api/finish', body: const {});
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(seen.last['finished'], isTrue);
      expect(seen.last['brand'], containsPair('name', 'سوق نور'));
      expect(seen.last['progress'], [
        {'text': 'Branch', 'state': 'done'},
      ]);
      await events.cancel();
    });

    test('the draft survives a restart and stays out of git', () async {
      await call('POST', '/api/brand', body: {'accent': '#0A7C66'});
      await s.stop();
      expect(
        File('${sessionDir(root).path}/session.json').existsSync(),
        isFalse,
      );
      expect(sessionDir(root).path, contains('.dart_tool'));
      s = StudioServer(
        root: root,
        tokens: _tokens,
        web: Directory('$_home/web'),
      );
      expect(s.brand.accent!.hex, '#0A7C66');
      await s.start();
    });
  });
}
