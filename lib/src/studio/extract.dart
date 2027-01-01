// Reads a brand from what already exists: a website, or the project itself.
// (Colours in a logo are read in the browser, which can decode any image.)

import 'dart:convert';
import 'dart:io';

import 'color.dart';

/// What was found, best guesses first.
class Found {
  /// Names, colours, fonts and logos.
  final List<String> names = [];

  /// Colour → where it came from, and how much it counts.
  final Map<Rgb, (String, double)> _colors = {};

  /// Font families.
  final List<String> fonts = [];

  /// Logo addresses or project paths.
  final List<String> logos = [];

  /// Adds [weight] to [c], keeping the clearest [source].
  void color(Rgb? c, String source, double weight) {
    if (c == null) return;
    // Greys, near-black and near-white say nothing about a brand.
    final o = Oklch.of(c);
    if (o.c < 0.04 || o.l < 0.12 || o.l > 0.97) return;
    final old = _colors[c];
    _colors[c] = old == null
        ? (source, weight)
        : (old.$2 >= weight ? old.$1 : source, old.$2 + weight);
  }

  /// Adds a name unless it is there.
  void name(String? s) {
    final t = _text(s ?? '');
    if (t.isNotEmpty && t.length <= 60 && !names.contains(t)) names.add(t);
  }

  /// Adds a font family unless it is generic.
  void font(String? s) {
    final t = (s ?? '').split(',').first.replaceAll(RegExp('["\']'), '').trim();
    if (t.isEmpty || t.length > 60 || !RegExp(r'^[\w \-]+$').hasMatch(t)) {
      return;
    }
    if (_generic.hasMatch(t) || fonts.contains(t)) return;
    fonts.add(t);
  }

  static final _generic = RegExp(
    '^(inherit|initial|unset|var|serif|sans-serif|monospace|cursive|system-ui|'
    'ui-.*|-apple-system|BlinkMacSystemFont|Arial|Helvetica( Neue)?|'
    'Segoe UI.*|Roboto Mono|Courier.*|Menlo|Consolas|Monaco|Times.*|Georgia|'
    'MaterialIcons|FontAwesome.*|Font Awesome.*|swiper-icons|icomoon|'
    r'Apple Color Emoji|Noto Color Emoji)$',
    caseSensitive: false,
  );

  /// The colours, near-duplicates merged, most telling first.
  List<Map<String, Object?>> get colors {
    final sorted = _colors.entries.toList()
      ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final kept = <Rgb, String>{};
    for (final e in sorted) {
      final o = Oklch.of(e.key);
      final near = kept.keys.any((k) {
        final p = Oklch.of(k);
        final dh = ((o.h - p.h + 540) % 360 - 180).abs();
        return dh < 14 && (o.l - p.l).abs() < 0.1 && (o.c - p.c).abs() < 0.07;
      });
      if (!near) kept[e.key] = e.value.$1;
      if (kept.length == 8) break;
    }
    return [
      for (final e in kept.entries) {'hex': e.key.hex, 'source': e.value},
    ];
  }

  /// To JSON, for the wizard.
  Map<String, Object?> toJson() => {
    'names': names.take(4).toList(),
    'colors': colors,
    'fonts': fonts.take(5).toList(),
    'logos': logos.take(6).toList(),
  };
}

String _text(String s) => s
    .replaceAll(RegExp('<[^>]*>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&#39;', "'")
    .replaceAll('&quot;', '"')
    .replaceAll('&nbsp;', ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// A problem to show to the person, in plain words.
class StudioException implements Exception {
  /// With a message for the person.
  const StudioException(this.message);

  /// What went wrong and what to do.
  final String message;

  @override
  String toString() => message;
}

const _maxBytes = 3 * 1024 * 1024;

/// Fetches [url] (http or https) with a time and size limit.
Future<({List<int> bytes, String type, Uri url})> fetch(
  Uri url, {
  String accept = '*/*',
  String userAgent = 'Mozilla/5.0 (compatible; ContrastStudio)',
}) async {
  if (!url.isScheme('http') && !url.isScheme('https') || url.host.isEmpty) {
    throw const StudioException('Use a web address, like example.com.');
  }
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 8)
    ..userAgent = userAgent;
  try {
    final req = await client.getUrl(url)
      ..headers.set(HttpHeaders.acceptHeader, accept);
    final res = await req.close().timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      await res.drain<void>();
      throw StudioException(
        '${url.host} answered with error ${res.statusCode}.',
      );
    }
    final bytes = <int>[];
    await for (final part in res.timeout(const Duration(seconds: 12))) {
      bytes.addAll(part);
      if (bytes.length > _maxBytes) {
        throw StudioException('${url.host} sent too much to read.');
      }
    }
    final last = res.redirects.isEmpty
        ? url
        : url.resolveUri(res.redirects.last.location);
    return (
      bytes: bytes,
      type: res.headers.contentType?.mimeType ?? '',
      url: last,
    );
  } on StudioException {
    rethrow;
  } on Exception {
    throw StudioException(
      'Could not reach ${url.host}. Check the address and your connection.',
    );
  } finally {
    client.close(force: true);
  }
}

/// Reads a brand from a public web page and its stylesheets.
Future<Found> fromWebsite(String address) async {
  final a = address.trim();
  final url = Uri.tryParse(a.contains('://') ? a : 'https://$a');
  if (url == null || (!url.host.contains('.') && url.host != 'localhost')) {
    throw const StudioException('Use a web address, like example.com.');
  }
  final page = await fetch(url, accept: 'text/html,*/*');
  final html = utf8.decode(page.bytes, allowMalformed: true);
  final found = Found();

  String? attr(String tag, String name) => RegExp(
    '\\b$name\\s*=\\s*("([^"]*)"|\'([^\']*)\'|([^\\s>]+))',
    caseSensitive: false,
  ).firstMatch(tag)?.let((m) => m.group(2) ?? m.group(3) ?? m.group(4));

  for (final m in RegExp(
    '<meta[^>]+>',
    caseSensitive: false,
  ).allMatches(html)) {
    final tag = m.group(0)!;
    final key = (attr(tag, 'name') ?? attr(tag, 'property') ?? '')
        .toLowerCase();
    final content = attr(tag, 'content');
    if (key == 'og:site_name' || key == 'application-name') {
      found.name(content);
    }
    if (key == 'theme-color' || key == 'msapplication-tilecolor') {
      found.color(Rgb.tryCss(content ?? ''), 'the page’s theme colour', 60);
    }
  }
  final title = RegExp(
    '<title[^>]*>([^<]*)</title>',
    caseSensitive: false,
  ).firstMatch(html)?.group(1);
  // "Home | Acme" or "Acme — the tagline": the shortest part is the name.
  if (title != null && found.names.isEmpty) {
    final parts =
        _text(title)
            .split(RegExp(r'\s+[|–—·:-]\s+'))
            .where((p) => !RegExp(r'^home$', caseSensitive: false).hasMatch(p))
            .toList()
          ..sort((a, b) => a.length.compareTo(b.length));
    if (parts.isNotEmpty) found.name(parts.first);
  }

  final sheets = <Uri>[];
  final icons = <String>[];
  for (final m in RegExp(
    '<link[^>]+>',
    caseSensitive: false,
  ).allMatches(html)) {
    final tag = m.group(0)!;
    final rel = (attr(tag, 'rel') ?? '').toLowerCase();
    final href = attr(tag, 'href')?.replaceAll('&amp;', '&');
    if (href == null) continue;
    final at = Uri.tryParse(href)?.let(page.url.resolveUri);
    if (at == null) continue;
    if (rel.contains('stylesheet')) sheets.add(at);
    if (at.host == 'fonts.googleapis.com') {
      for (final f in at.queryParametersAll['family'] ?? const <String>[]) {
        for (final one in f.split('|')) {
          found.font(one.split(':').first);
        }
      }
    }
    if (rel.contains('icon')) icons.add('$at');
  }
  for (final m in RegExp('<img[^>]+>', caseSensitive: false).allMatches(html)) {
    final tag = m.group(0)!;
    final src = attr(tag, 'src')?.replaceAll('&amp;', '&');
    if (src == null || src.startsWith('data:')) continue;
    if (!tag.toLowerCase().contains('logo')) continue;
    final at = Uri.tryParse(src)?.let(page.url.resolveUri);
    if (at != null) found.logos.add('$at');
  }
  found.logos.addAll(icons.reversed);

  final css = StringBuffer();
  for (final m in RegExp(
    '<style[^>]*>([\\s\\S]*?)</style>',
    caseSensitive: false,
  ).allMatches(html)) {
    css.writeln(m.group(1));
  }
  final texts = await Future.wait(
    sheets.take(8).map((s) async {
      try {
        return utf8.decode(
          (await fetch(s, accept: 'text/css,*/*')).bytes,
          allowMalformed: true,
        );
      } on StudioException {
        return ''; // One missing stylesheet is no reason to stop.
      }
    }),
  );
  texts.forEach(css.writeln);
  _readCss('$css', found, 'the website’s styles');
  if (found.colors.isEmpty && found.fonts.isEmpty && found.logos.isEmpty) {
    throw StudioException(
      'Nothing to read on ${url.host}: the page may be drawn by a script. Upload the logo instead.',
    );
  }
  return found;
}

final _cssColor = RegExp(
  r'#[0-9a-fA-F]{3,8}\b|(?:rgba?|hsla?|oklch)\([^()]*\)',
);
final _brandVar = RegExp(
  '(primary|brand|accent|main|theme)',
  caseSensitive: false,
);

void _readCss(String css, Found found, String source) {
  // Custom properties first: they are where a brand is written down.
  for (final m in RegExp(r'--([\w-]+)\s*:\s*([^;{}]+)').allMatches(css)) {
    final name = m.group(1)!;
    final c = _cssColor.firstMatch(m.group(2)!)?.group(0);
    if (c != null && _brandVar.hasMatch(name)) {
      final plain = RegExp(
        r'^(color-)?(primary|brand|accent|main|theme)(-(color|500|600|default))?$',
        caseSensitive: false,
      ).hasMatch(name);
      found.color(Rgb.tryCss(c), '--$name in $source', plain ? 50 : 12);
    }
  }
  // Then how often each colour paints something.
  final uses = <Rgb, int>{};
  for (final m in RegExp(
    r'(?:background(?:-color)?|(?<![-\w])color|fill|border-color)\s*:\s*([^;{}]+)',
  ).allMatches(css)) {
    for (final c in _cssColor.allMatches(m.group(1)!)) {
      final rgb = Rgb.tryCss(c.group(0)!);
      if (rgb != null) uses[rgb] = (uses[rgb] ?? 0) + 1;
    }
  }
  for (final e in uses.entries) {
    found.color(e.key, source, e.value.clamp(0, 30).toDouble());
  }
  for (final m in RegExp(r'font-family\s*:\s*([^;{}]+)').allMatches(css)) {
    found.font(m.group(1));
  }
}

/// Reads a brand from the Flutter or web project in [root].
Found fromProject(Directory root) {
  final found = Found();
  final files = <File>[];
  void walk(Directory d, int depth) {
    if (depth > 7 || files.length > 1500) return;
    final List<FileSystemEntity> all;
    try {
      all = d.listSync(followLinks: false);
    } on FileSystemException {
      return;
    }
    for (final e in all) {
      final name = e.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (e is Directory) {
        if (name.startsWith('.') || _skip.contains(name)) continue;
        walk(e, depth + 1);
      } else if (e is File) {
        files.add(e);
      }
    }
  }

  walk(root, 0);
  for (final f in files) {
    final path = f.path
        .substring(root.path.length)
        .replaceAll(r'\', '/')
        .replaceFirst(RegExp('^/'), '');
    if (RegExp(
          r'(^|/|[-_])(logo|brand|mark)[^/]*\.(png|svg|jpe?g|webp)$',
          caseSensitive: false,
        ).hasMatch(path) &&
        f.lengthSync() < _maxBytes) {
      found.logos.add(path);
    }
    if (f.lengthSync() > 400 * 1024) continue;
    if (path == 'pubspec.yaml') {
      final y = f.readAsStringSync();
      final n = RegExp(
        r'^name:\s*(\w+)',
        multiLine: true,
      ).firstMatch(y)?.group(1);
      if (n != null) {
        final words = n.split('_').where((w) => w.isNotEmpty).join(' ');
        found.name('${words[0].toUpperCase()}${words.substring(1)}');
      }
      for (final m in RegExp(
        r'^\s*-\s*family:\s*(.+)$',
        multiLine: true,
      ).allMatches(y)) {
        found.font(m.group(1));
      }
    } else if (path.endsWith('.dart')) {
      if (path.startsWith('lib/design_system/')) continue;
      final s = f.readAsStringSync();
      for (final m in RegExp(
        r'(\w*)\s*[:=]\s*(?:const\s+)?Color\(\s*0x[fF]{2}([0-9a-fA-F]{6})\s*\)',
      ).allMatches(s)) {
        final role = m.group(1)!;
        final told = role == 'seedColor' || _brandVar.hasMatch(role)
            ? 40.0
            : 4.0;
        found.color(Rgb.tryHex(m.group(2)!), path, told);
      }
      for (final m in RegExp(
        "(?:fontFamily:|withFamily\\()\\s*['\"]([^'\"]+)",
      ).allMatches(s)) {
        found.font(m.group(1));
      }
      for (final m in RegExp(
        r'GoogleFonts\.([a-z]\w+?)(?:TextTheme)?\(',
      ).allMatches(s)) {
        found.font(
          m
              .group(1)!
              .replaceAllMapped(RegExp('[A-Z]'), (c) => ' ${c[0]}')
              .let((w) => '${w[0].toUpperCase()}${w.substring(1)}'),
        );
      }
    } else if (RegExp(r'\.(css|scss)$').hasMatch(path)) {
      _readCss(f.readAsStringSync(), found, path);
    } else if (RegExp(r'tailwind\.config\.\w+$').hasMatch(path)) {
      for (final m in RegExp(
        '[\'"]?(\\w+)[\'"]?\\s*:\\s*[\'"](#[0-9a-fA-F]{3,8})[\'"]',
      ).allMatches(f.readAsStringSync())) {
        found.color(
          Rgb.tryHex(m.group(2)!),
          path,
          _brandVar.hasMatch(m.group(1)!) ? 40 : 5,
        );
      }
    }
  }
  return found;
}

const _skip = {
  'build',
  'node_modules',
  'ios',
  'android',
  'macos',
  'windows',
  'linux',
  'Pods',
  'dist',
  'out',
  'coverage',
  'vendor',
};

extension<T extends Object> on T {
  R let<R>(R Function(T it) f) => f(this);
}
