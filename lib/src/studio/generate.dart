// Writes a brand into a Flutter project as a design system.

import 'dart:convert';
import 'dart:io';

import 'brand.dart';
import 'color.dart';
import 'extract.dart';

/// What [generate] did.
class GenerateResult {
  /// Files written, relative to the project.
  final List<String> files = [];

  /// Things a person or Claude still has to do.
  final List<String> todo = [];

  /// What was adjusted or could not be done.
  final List<String> notes = [];

  /// To JSON.
  Map<String, Object?> toJson() => {
    'files': files,
    'todo': todo,
    'notes': notes,
  };
}

/// Downloads the files of a Google Fonts [family]; replaced in tests.
typedef FontFetcher =
    Future<Map<int, List<int>>> Function(String family, String sample);

/// The weights the type scale uses.
const fontWeights = [400, 500, 600, 700];

/// The TrueType files of a Google Fonts [family], by weight. [sample] is a
/// script the font must cover (`latin` or `arabic`).
Future<Map<int, List<int>>> googleFont(String family, String sample) async {
  final name = Uri.encodeQueryComponent(family);
  // A family does not always have all four weights: ask for each.
  final out = <int, List<int>>{};
  for (final w in fontWeights) {
    try {
      // Without a modern browser's name the service answers with TrueType,
      // the format Flutter reads.
      final css = await fetch(
        Uri.parse(
          'https://fonts.googleapis.com/css2?family=$name:wght@$w&subset=$sample',
        ),
        userAgent: 'ContrastStudio',
      );
      final url = RegExp(
        r'url\((https://fonts\.gstatic\.com/[^)]+\.ttf)\)',
      ).firstMatch(utf8.decode(css.bytes))?.group(1);
      if (url != null) out[w] = (await fetch(Uri.parse(url))).bytes;
    } on StudioException {
      continue;
    }
  }
  if (out.isEmpty) {
    throw StudioException(
      'Could not download the font $family. Check the name and your connection.',
    );
  }
  return out;
}

/// Writes [brand] into the Flutter project in [root].
Future<GenerateResult> generate({
  required Directory root,
  required Brand brand,
  required Map<String, Object?> tokens,
  required String Function(String name) template,
  Directory? draft,
  FontFetcher fonts = googleFont,
}) async {
  final result = GenerateResult();
  final pubspec = File('${root.path}/pubspec.yaml');
  if (!pubspec.existsSync()) {
    throw const StudioException(
      'There is no Flutter project here (no pubspec.yaml).',
    );
  }
  var yaml = pubspec.readAsStringSync();
  final package = RegExp(
    r'^name:\s*(\w+)',
    multiLine: true,
  ).firstMatch(yaml)?.group(1);
  if (package == null) {
    throw const StudioException('pubspec.yaml has no name.');
  }

  void write(String path, List<int> bytes) {
    File('${root.path}/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    result.files.add(path);
  }

  void text(String path, String s) => write(path, utf8.encode(s));

  // The logo: drafts keep it beside the draft, a project under assets/.
  var logo = '';
  if (brand.logo.isNotEmpty) {
    const at = 'assets/brand/logo.png';
    final uploaded = draft == null ? null : File('${draft.path}/logo.png');
    final existing = File('${root.path}/${brand.logo}');
    if (uploaded != null && uploaded.existsSync()) {
      write(at, uploaded.readAsBytesSync());
      logo = at;
      final source = File('${draft!.path}/logo.svg');
      if (source.existsSync()) {
        write('design/logo.svg', source.readAsBytesSync());
      }
    } else if (existing.existsSync()) {
      logo = brand.logo;
    } else {
      result.notes.add(
        'The logo ${brand.logo} is missing, so the name is shown instead.',
      );
    }
  }

  // Fonts.
  final families = <String, Map<int, String>>{};
  for (final (family, script) in [
    (brand.font, 'latin'),
    (brand.arabicFont, 'arabic'),
  ]) {
    if (family.isEmpty || families.containsKey(family)) continue;
    final base = family.replaceAll(' ', '');
    final have = {
      for (final w in fontWeights)
        if (File('${root.path}/assets/fonts/$base-$w.ttf').existsSync())
          w: 'assets/fonts/$base-$w.ttf',
    };
    if (have.isNotEmpty) {
      families[family] = have;
      continue;
    }
    try {
      final files = await fonts(family, script);
      families[family] = {
        for (final e in files.entries) e.key: 'assets/fonts/$base-${e.key}.ttf',
      };
      for (final e in files.entries) {
        write('assets/fonts/$base-${e.key}.ttf', e.value);
      }
    } on StudioException catch (e) {
      result.notes.add('${e.message} The system font is used until then.');
    }
  }

  final used = brand.merge({
    'logo': logo,
    'font': families.containsKey(brand.font) ? brand.font : '',
    'arabicFont': families.containsKey(brand.arabicFont)
        ? brand.arabicFont
        : '',
  });
  final resolved = ResolvedBrand(used, tokens);
  result.notes.addAll(resolved.notes);
  for (final c in resolved.checks.where((c) => !c.passes)) {
    result.notes.add(
      '${c.name} is ${c.ratio.toStringAsFixed(1)}:1 and needs ${c.minimum}:1.',
    );
  }

  text('design/brand.json', brand.merge({'logo': logo}).encode());
  text('design/tokens.json', designTokens(used, resolved, tokens));
  text('design/DESIGN_SYSTEM.md', _readme(used, resolved));
  text('lib/design_system/brand.dart', brandDart(used, resolved));
  text('lib/design_system/preview.dart', template('preview.dart'));
  text(
    'test/design_system_test.dart',
    template('test.dart').replaceAll('@@IMPORTS@@', _imports(package)),
  );
  if (brand.github.checks && brand.github.target != 'local') {
    text('.github/workflows/design-system.yml', template('workflow.yml'));
  }

  // pubspec.yaml: assets and fonts.
  final edit = PubspecEditor(yaml);
  if (logo.isNotEmpty) edit.addAsset(logo);
  for (final e in families.entries) {
    edit.addFont(e.key, e.value);
  }
  yaml = edit.toString();
  if (yaml != pubspec.readAsStringSync()) {
    pubspec.writeAsStringSync(yaml);
    result.files.add('pubspec.yaml');
  }
  result.todo.addAll(edit.manual);
  if (!RegExp(r'^\s+flutter_localizations:', multiLine: true).hasMatch(yaml)) {
    result.todo.add(
      'Add flutter_localizations (sdk: flutter) to the dependencies.',
    );
  }
  if (!_usesBrand(root)) {
    result.todo.add(
      'Use the brand in the app: theme: Brand.lightTheme, darkTheme: Brand.darkTheme (lib/design_system/brand.dart).',
    );
  }
  return result;
}

/// The test's imports, in the order the `directives_ordering` lint wants.
String _imports(String package) {
  final all = [
    ('contrast', 'contrast.dart'),
    ('flutter', 'material.dart'),
    ('flutter_test', 'flutter_test.dart'),
    (package, 'design_system/brand.dart'),
    (package, 'design_system/preview.dart'),
  ]..sort((a, b) => a.$1 == b.$1 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1));
  return [for (final (p, f) in all) "import 'package:$p/$f';"].join('\n');
}

bool _usesBrand(Directory root) {
  final lib = Directory('${root.path}/lib');
  if (!lib.existsSync()) return false;
  return lib
      .listSync(recursive: true, followLinks: false)
      .whereType<File>()
      .where(
        (f) => f.path.endsWith('.dart') && !f.path.contains('design_system'),
      )
      .any((f) => f.readAsStringSync().contains('Brand.lightTheme'));
}

String _dartString(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";

String _dartColor(String hex) => 'Color(0xFF${hex.substring(1)})';

/// The Dart source of `lib/design_system/brand.dart`.
String brandDart(Brand b, ResolvedBrand r) {
  final al = r.accentLight?.hex ?? r.light['action']!;
  final ad = r.accentDark?.hex ?? r.dark['action']!;
  String ink(String hex) => Rgb.tryHex(hex)!.ink.hex;
  final typography = b.font.isEmpty && b.arabicFont.isEmpty
      ? null
      : b.font.isEmpty
      // The system font, with a family of its own for Arabic.
      ? 'ContrastTypography.withFamily(${_dartString(b.arabicFont)})'
      : 'ContrastTypography.withFamily(${_dartString(b.font)}'
            '${b.arabicFont.isEmpty ? '' : ', fallback: const [${_dartString(b.arabicFont)}]'})';
  String theme(String base, Map<String, String> changed) {
    final roles = [
      for (final e in changed.entries)
        '${e.key}: const ${_dartColor(e.value)},',
    ].join();
    final args = [
      if (typography != null) 'typography: _typography,',
      if (changed.isNotEmpty) 'colors: ContrastColors.$base.copyWith($roles),',
    ];
    return args.isEmpty
        ? 'ContrastTheme.$base'
        : 'ContrastTheme.$base.copyWith(${args.join()})';
  }

  final image =
      'Image.asset(${_dartString(b.logo)}, height: height, '
      'fit: BoxFit.contain, semanticLabel: semanticLabel,';
  final logo = b.logo.isEmpty
      ? '''
    // No logo yet: the name stands in for it.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(semanticLabel, style: context.type.titleLarge.emphasized),
    );'''
      : switch (b.logoOnDark) {
          LogoOnDark.same => '    return $image);',
          LogoOnDark.tint =>
            '''
    final dark = context.colors.brightness == Brightness.dark;
    // One colour, so it takes the ink of the dark theme.
    return $image color: dark ? context.colors.textPrimary : null);''',
          LogoOnDark.tile =>
            '''
    final image = $image);
    if (context.colors.brightness == Brightness.light) return image;
    // Its colours need a light ground.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ContrastColors.light.surface,
        borderRadius: ContrastRadius.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(ContrastSpace.xs),
        child: image,
      ),
    );''',
        };
  return '''
// Written by Contrast Studio from design/brand.json. Change the brand there or
// with /contrast:studio, then run `dart run contrast:studio generate`.
// contrast-ignore-file: hue-color, raw-color — this file defines the brand.
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// ${b.name.replaceAll('\n', ' ')} on Contrast: the themes, the brand colour and the logo.
abstract final class Brand {
  /// The product name.
  static const String name = ${_dartString(b.name)};
${typography == null ? '' : '\n  static final ContrastTypography _typography = $typography;\n'}
  /// Contrast in this brand, light.
  static final ContrastTheme light = ${theme('light', r.changedLight)};

  /// Contrast in this brand, dark.
  static final ContrastTheme dark = ${theme('dark', r.changedDark)};

  /// For `MaterialApp.theme`.
  static final ThemeData lightTheme = _material(
    light,
    const BrandAccent(accent: ${_dartColor(al)}, onAccent: ${_dartColor(ink(al))}),
  );

  /// For `MaterialApp.darkTheme`.
  static final ThemeData darkTheme = _material(
    dark,
    const BrandAccent(accent: ${_dartColor(ad)}, onAccent: ${_dartColor(ink(ad))}),
  );

  static ThemeData _material(ContrastTheme theme, BrandAccent accent) =>
      ContrastTheme.material(theme).copyWith(extensions: [theme, accent]);
}

/// The brand colour, for brand moments: the logo, an illustration, one hero.
/// ${b.accentUse == AccentUse.action ? 'It is also the main button (ContrastColors.action).' : 'Buttons stay in ink.'} Never use it for status or selection.
@immutable
class BrandAccent extends ThemeExtension<BrandAccent> {
  /// A brand colour and what is written on it.
  const BrandAccent({required this.accent, required this.onAccent});

  /// The brand colour of this theme.
  final Color accent;

  /// Text and icons on [accent]; at least 4.5:1.
  final Color onAccent;

  /// The brand colour of the nearest theme.
  static BrandAccent of(BuildContext context) =>
      Theme.of(context).extension<BrandAccent>()!;

  @override
  BrandAccent copyWith({Color? accent, Color? onAccent}) => BrandAccent(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
  );

  @override
  BrandAccent lerp(covariant BrandAccent? other, double t) => BrandAccent(
    accent: Color.lerp(accent, other?.accent, t)!,
    onAccent: Color.lerp(onAccent, other?.onAccent, t)!,
  );
}

/// The logo, right for the theme it is on.
class BrandLogo extends StatelessWidget {
  /// The logo, [height] tall.
  const BrandLogo({
    super.key,
    this.height = ContrastSize.iconMd,
    this.semanticLabel = Brand.name,
  });

  /// How tall it is.
  final double height;

  /// What screen readers say.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
$logo
  }
}
''';
}

/// The brand in the Design Tokens format, for Figma and other tools.
String designTokens(Brand b, ResolvedBrand r, Map<String, Object?> tokens) {
  Map<String, Object?> colors(Map<String, String> roles, Rgb? accent) => {
    for (final e in roles.entries)
      e.key: {r'$type': 'color', r'$value': e.value},
    if (accent != null) ...{
      'brandAccent': {r'$type': 'color', r'$value': accent.hex},
      'onBrandAccent': {r'$type': 'color', r'$value': accent.ink.hex},
    },
  };
  Map<String, Object?> sizes(String key) => {
    for (final t in tokens[key]! as List<Object?>)
      (t! as Map<String, Object?>)['name']! as String: {
        r'$type': 'dimension',
        r'$value': {
          'value': (t as Map<String, Object?>)['value'],
          'unit': 'px',
        },
      },
  };
  final family = [
    if (b.font.isNotEmpty) b.font,
    if (b.arabicFont.isNotEmpty) b.arabicFont,
    'system-ui',
  ];
  return '${const JsonEncoder.withIndent('  ').convert({
    r'$description': '${b.name} on Contrast. Written by Contrast Studio.',
    'color': {'light': colors(r.light, r.accentLight), 'dark': colors(r.dark, r.accentDark)},
    'type': {
      for (final t in (tokens['type']! as List<Object?>).cast<Map<String, Object?>>()) t['name']! as String: {
          r'$type': 'typography',
          r'$value': {
            'fontFamily': family,
            'fontSize': {'value': t['size'], 'unit': 'px'},
            'fontWeight': t['weight'],
            'lineHeight': t['lineHeight'],
          },
        },
    },
    'space': sizes('space'),
    'radius': sizes('radius'),
  })}\n';
}

String _readme(Brand b, ResolvedBrand r) {
  final low = r.checks.where((c) => c.minimum == 4.5).map((c) => c.ratio);
  final least = low.reduce((a, c) => a < c ? a : c);
  return '''
# ${b.name} design system

Built on [Contrast](https://github.com/ayhambasheer-rgb/contrast) with Contrast Studio.

| | |
|---|---|
| Brand colour | ${r.accentLight == null ? 'none' : '`${r.accentLight!.hex}` light, `${r.accentDark!.hex}` dark'} |
| Where it appears | ${b.accentUse == AccentUse.action ? 'Brand moments and the main button' : 'Brand moments only'} |
| Greys | ${switch (b.neutral) {
    NeutralTone.pure => 'neutral',
    NeutralTone.warm => 'a trace of warmth',
    NeutralTone.cool => 'a trace of blue',
  }} |
| Font | ${b.font.isEmpty ? 'system font' : b.font}${b.arabicFont.isEmpty ? '' : ', ${b.arabicFont} for Arabic'} |
| Lowest text contrast | ${least.toStringAsFixed(1)}:1 (4.5:1 is the minimum) |
${r.notes.isEmpty ? '' : '\n${r.notes.map((n) => '- $n').join('\n')}\n'}
## Files

- `design/brand.json`: the brand. Edit it here or with `/contrast:studio`.
- `design/tokens.json`: the same values for Figma and other tools (Design Tokens format).
- `lib/design_system/brand.dart`: the themes, `BrandAccent` and `BrandLogo` for the app.
- `lib/design_system/preview.dart`: the design system as an app.
- `test/design_system_test.dart`: checks that everything stays readable.

## Use it

```dart
MaterialApp(theme: Brand.lightTheme, darkTheme: Brand.darkTheme)
```

See it: `flutter run -t lib/design_system/preview.dart`

After changing `design/brand.json`: `dart run contrast:studio generate`

Selection, focus and status stay black and white on purpose, so they work for people who cannot see the brand colour.${b.font.isEmpty && b.arabicFont.isEmpty ? '' : '\n\nThe fonts come from Google Fonts. Most are under the SIL Open Font License; check yours before you ship.'}
''';
}

/// Adds assets and fonts to a pubspec without touching anything else in it.
/// What it cannot place safely it leaves to a person, in [manual].
class PubspecEditor {
  /// Edits [source].
  PubspecEditor(String source) : _lines = source.split('\n');

  final List<String> _lines;

  /// Lines to add by hand.
  final List<String> manual = [];

  @override
  String toString() => _lines.join('\n');

  /// The index after the last line of the block that starts at [start].
  int _end(int start, int indent) {
    var i = start + 1;
    var last = start + 1;
    for (; i < _lines.length; i++) {
      final l = _lines[i];
      if (l.trim().isEmpty || l.trimLeft().startsWith('#')) continue;
      if (l.length - l.trimLeft().length <= indent) break;
      last = i + 1;
    }
    return last;
  }

  int _flutter() {
    final i = _lines.indexWhere(
      (l) => RegExp(r'^flutter:\s*(#.*)?$').hasMatch(l),
    );
    if (i >= 0) return i;
    if (_lines.any((l) => l.startsWith('flutter:'))) return -1;
    while (_lines.isNotEmpty && _lines.last.trim().isEmpty) {
      _lines.removeLast();
    }
    _lines.addAll(['', 'flutter:', '']);
    return _lines.length - 2;
  }

  void _add(String key, List<String> item, String toldAs) {
    final at = _flutter();
    if (at < 0) {
      manual.add('Add to pubspec.yaml under flutter › $key: $toldAs');
      return;
    }
    final end = _end(at, 0);
    final k = _lines.indexWhere((l) => RegExp('^  $key:').hasMatch(l), at);
    if (k < 0 || k >= end) {
      _lines.insertAll(at + 1, ['  $key:', ...item]);
    } else if (RegExp('^  $key:\\s*(#.*)?\$').hasMatch(_lines[k])) {
      // Match the list's own indentation.
      final first = _lines.indexWhere((l) => l.trimLeft().startsWith('- '), k);
      final pad = first > k && first < end
          ? _lines[first].length - _lines[first].trimLeft().length
          : 4;
      var stop = _end(k, 2);
      if (pad <= 2) {
        // The items sit at the key's own depth: the list ends at the first
        // line of that depth that is not an item.
        stop = k + 1;
        for (var i = k + 1; i < _lines.length; i++) {
          final l = _lines[i];
          if (l.trim().isEmpty || l.trimLeft().startsWith('#')) continue;
          final depth = l.length - l.trimLeft().length;
          if (depth < pad || depth == pad && !l.trimLeft().startsWith('- ')) {
            break;
          }
          stop = i + 1;
        }
      }
      _lines.insertAll(stop, item.map((l) => '${' ' * pad}${l.substring(4)}'));
    } else {
      manual.add('Add to pubspec.yaml under flutter › $key: $toldAs');
    }
  }

  /// Declares [path].
  void addAsset(String path) {
    final dir = path.substring(0, path.lastIndexOf('/') + 1);
    final there = _lines.any((l) {
      final t = l.trim().replaceAll(RegExp('["\']'), '');
      return t == '- $path' || (dir.isNotEmpty && t == '- $dir');
    });
    if (!there) _add('assets', ['    - $path'], path);
  }

  /// Declares [family] with its [files] by weight.
  void addFont(String family, Map<int, String> files) {
    final there = _lines.any(
      (l) => l.trim().replaceAll(RegExp('["\']'), '') == '- family: $family',
    );
    if (there) return;
    _add('fonts', [
      '    - family: $family',
      '      fonts:',
      for (final e in files.entries) ...[
        '        - asset: ${e.value}',
        '          weight: ${e.key}',
      ],
    ], '$family (${files.values.join(', ')})');
  }
}
