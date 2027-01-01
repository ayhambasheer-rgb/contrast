// The local server behind Contrast Studio. It listens on this computer only
// (127.0.0.1), and answers only to requests that carry its token.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'brand.dart';
import 'extract.dart';

/// Where a session keeps its draft, inside the project but never committed.
Directory sessionDir(Directory root) =>
    Directory('${root.path}/.dart_tool/contrast_studio');

/// One Studio session: a draft of a brand, the page that edits it, and the
/// Claude Code session that waits for it.
class StudioServer {
  /// A session for the project in [root].
  StudioServer({required this.root, required this.tokens, required this.web}) {
    final saved = [
      File('${sessionDir(root).path}/brand.json'),
      File('${root.path}/design/brand.json'),
    ].where((f) => f.existsSync()).firstOrNull;
    if (saved != null) {
      try {
        brand = Brand.fromJson(
          jsonDecode(saved.readAsStringSync()) as Map<String, Object?>,
        );
      } on Object {
        // A broken file is a fresh start, not a crash.
      }
    }
  }

  /// The project.
  final Directory root;

  /// Contrast's own values (`data/tokens.json`).
  final Map<String, Object?> tokens;

  /// The built wizard page.
  final Directory web;

  /// Unguessable, so no other page or program can drive the session.
  final String token = () {
    final r = Random.secure();
    return [
      for (var i = 0; i < 24; i++)
        r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }();

  late final HttpServer _http;
  final _pages = <HttpResponse>{};
  final _submitted = <Completer<void>>[];
  final _closed = Completer<void>();

  /// The draft.
  Brand brand = const Brand();

  /// What Claude reported, oldest first.
  final List<Map<String, Object?>> progress = [];

  /// Whether the person pressed Generate.
  bool submitted = false;

  /// Whether Claude said that everything is in place.
  bool finished = false;

  /// Completes when the session ends.
  Future<void> get closed => _closed.future;

  /// The port it listens on.
  int get port => _http.port;

  /// The address to open.
  Uri get address =>
      Uri.parse('http://127.0.0.1:$port/').replace(fragment: 't=$token');

  /// Starts listening; [port] 0 picks a free one.
  Future<void> start({int port = 0}) async {
    _http = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    sessionDir(root).createSync(recursive: true);
    final f = File('${sessionDir(root).path}/session.json')
      ..writeAsStringSync(
        jsonEncode({'port': this.port, 'token': token, 'pid': pid}),
      );
    if (!Platform.isWindows) {
      // The token is a key: only this user may read it.
      await Process.run('chmod', ['600', f.path]);
    }
    unawaited(_serve());
  }

  Future<void> _serve() async {
    await for (final r in _http) {
      unawaited(_handle(r));
    }
  }

  /// Ends the session.
  Future<void> stop() async {
    if (_closed.isCompleted) return;
    _closed.complete();
    for (final p in _pages.toList()) {
      unawaited(p.close().catchError((Object _) => null));
    }
    final f = File('${sessionDir(root).path}/session.json');
    if (f.existsSync()) f.deleteSync();
    await _http.close(force: true);
  }

  static const _types = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript; charset=utf-8',
    'css': 'text/css; charset=utf-8',
    'svg': 'image/svg+xml',
  };

  Future<void> _handle(HttpRequest r) async {
    final res = r.response;
    res.headers
      ..set('X-Content-Type-Options', 'nosniff')
      ..set('Referrer-Policy', 'no-referrer')
      ..set('Cache-Control', 'no-store')
      ..set('X-Frame-Options', 'DENY');
    try {
      // A page elsewhere cannot reach in by pointing its own name at
      // 127.0.0.1: the host must be ours.
      final host = r.headers.host;
      if ((host != '127.0.0.1' && host != 'localhost') ||
          r.headers.port != port) {
        return _fail(res, 403, 'Wrong host.');
      }
      final path = r.uri.path;
      if (path.startsWith('/api/')) {
        final sent =
            r.headers.value('x-studio-token') ?? r.uri.queryParameters['t'];
        if (sent != token) return _fail(res, 403, 'Wrong token.');
        return await _api(r, path.substring(5));
      }
      if (r.method != 'GET') return _fail(res, 405, 'Only GET.');
      final name = path == '/' ? 'index.html' : path.substring(1);
      // Only the files of the page itself.
      final file = File('${web.path}/$name');
      if (!RegExp(r'^[\w-]+\.(html|js|css|svg)$').hasMatch(name) ||
          !file.existsSync()) {
        return _fail(res, 404, 'Not found.');
      }
      res.headers
        ..set('Content-Type', _types[name.split('.').last]!)
        ..set(
          'Content-Security-Policy',
          "default-src 'self'; img-src 'self' data: blob:; "
              "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; "
              "font-src https://fonts.gstatic.com; frame-ancestors 'none'",
        );
      await res.addStream(file.openRead());
      await res.close();
    } on StudioException catch (e) {
      _fail(res, 422, e.message);
    } on FormatException {
      _fail(res, 400, 'That could not be read.');
    } on Object catch (e) {
      stderr.writeln('studio: $e');
      _fail(res, 500, 'Something went wrong in Contrast Studio.');
    }
  }

  void _fail(HttpResponse res, int status, String message) {
    try {
      res.statusCode = status;
      _send(res, {'error': message});
    } on StateError {
      // The answer had already started.
    }
  }

  void _send(HttpResponse res, Object? json) {
    res.headers.contentType = ContentType.json;
    res.write(jsonEncode(json));
    unawaited(res.close());
  }

  Future<List<int>> _body(HttpRequest r, {int max = 64 * 1024}) async {
    final out = <int>[];
    await for (final part in r) {
      out.addAll(part);
      if (out.length > max) {
        throw const StudioException('That file is too large (8 MB at most).');
      }
    }
    return out;
  }

  Future<Map<String, Object?>> _json(HttpRequest r, {int? max}) async {
    final v = jsonDecode(utf8.decode(await _body(r, max: max ?? 64 * 1024)));
    if (v is! Map<String, Object?>) throw const FormatException();
    return v;
  }

  Map<String, Object?> _state() => {
    'brand': brand.toJson(),
    'resolved': ResolvedBrand(brand, tokens).toJson(),
    'slug': brand.slug,
    'submitted': submitted,
    'finished': finished,
    'progress': progress,
  };

  /// Changes the draft, keeps it, and tells every open page.
  void update(Map<String, Object?> patch) {
    brand = brand.merge(patch);
    File('${sessionDir(root).path}/brand.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(brand.encode());
    _tell();
  }

  void _tell() {
    final line = 'data: ${jsonEncode(_state())}\n\n';
    for (final p in _pages.toList()) {
      // Not buffered (see `events`), and never flushed: a second write during
      // a flush would throw. A page that left is removed by its `done`.
      p.write(line);
    }
  }

  Future<void> _api(HttpRequest r, String path) async {
    final res = r.response;
    switch ((r.method, path)) {
      case ('GET', 'state'):
        _send(res, _state());

      case ('GET', 'events'):
        res.headers
          // Without the charset Dart writes Latin-1, and an Arabic name fails.
          ..set('Content-Type', 'text/event-stream; charset=utf-8')
          ..set('Connection', 'keep-alive');
        res.bufferOutput = false;
        res.write('data: ${jsonEncode(_state())}\n\n');
        _pages.add(res);
        unawaited(
          res.done
              .catchError((Object _) => null)
              .whenComplete(() => _pages.remove(res)),
        );

      case ('GET', 'project'):
        _send(res, await projectFacts(root));

      case ('GET', 'logo'):
        final f = [
          File('${sessionDir(root).path}/logo.png'),
          if (brand.logo.isNotEmpty) File('${root.path}/${brand.logo}'),
        ].where((f) => f.existsSync()).firstOrNull;
        if (f == null) return _fail(res, 404, 'No logo yet.');
        res.headers.set('Content-Type', 'image/png');
        await res.addStream(f.openRead());
        await res.close();

      case ('POST', 'brand'):
        update(await _json(r));
        _send(res, _state());

      // {png: base64, svg?: text, onDark?: …}: the page turns any image into
      // a PNG, which is what Flutter draws.
      case ('POST', 'logo'):
        final j = await _json(r, max: 12 * 1024 * 1024);
        final png = base64Decode(j['png'] as String? ?? '');
        if (png.length < 8 || png[0] != 0x89 || png[1] != 0x50) {
          throw const StudioException('That is not an image.');
        }
        final dir = sessionDir(root)..createSync(recursive: true);
        File('${dir.path}/logo.png').writeAsBytesSync(png);
        final svg = File('${dir.path}/logo.svg');
        final text = j['svg'];
        if (text is String && text.contains('<svg')) {
          svg.writeAsStringSync(text);
        } else if (svg.existsSync()) {
          svg.deleteSync();
        }
        update({
          'logo': 'assets/brand/logo.png',
          if (j['onDark'] != null) 'logoOnDark': j['onDark'],
        });
        _send(res, _state());

      // An image the page found on a website or in the project, so that the
      // page can read its pixels.
      case ('POST', 'image'):
        final from = (await _json(r))['from'] as String? ?? '';
        final List<int> bytes;
        var type = '';
        if (from.startsWith('http')) {
          final got = await fetch(Uri.parse(from), accept: 'image/*');
          bytes = got.bytes;
          type = got.type;
        } else {
          final f = File('${root.path}/$from');
          if (from.contains('..') || from.startsWith('/') || !f.existsSync()) {
            throw const StudioException('That image is not there any more.');
          }
          bytes = f.readAsBytesSync();
          final ext = from.split('.').last.toLowerCase();
          type = switch (ext) {
            'svg' => 'image/svg+xml',
            'png' => 'image/png',
            'webp' => 'image/webp',
            'jpg' || 'jpeg' => 'image/jpeg',
            _ => '',
          };
        }
        if (!type.startsWith('image/')) {
          throw const StudioException('That address is not an image.');
        }
        _send(res, {'type': type, 'data': base64Encode(bytes)});

      case ('POST', 'extract'):
        final j = await _json(r);
        final found = j['from'] == 'project'
            ? fromProject(root)
            : await fromWebsite(j['url'] as String? ?? '');
        _send(res, found.toJson());

      case ('POST', 'generate'):
        update(await _json(r));
        submitted = true;
        finished = false;
        progress.clear();
        _tell();
        for (final w in _submitted) {
          w.complete();
        }
        _submitted.clear();
        _send(res, _state());

      // From the command line: Claude waiting, reporting and finishing.
      case ('GET', 'wait'):
        if (!submitted) {
          final w = Completer<void>();
          _submitted.add(w);
          await Future.any([w.future, closed]);
        }
        _send(res, {'submitted': submitted, 'brand': brand.toJson()});

      case ('POST', 'progress'):
        final j = await _json(r);
        progress.add({
          'text': '${j['text'] ?? ''}',
          'state': const {'doing', 'done', 'failed'}.contains(j['state'])
              ? j['state']
              : 'done',
          if (j['url'] is String &&
              (j['url']! as String).startsWith('https://'))
            'url': j['url'],
        });
        // One line per step: a finished step replaces the same one under way.
        final last = progress.last;
        progress.removeWhere(
          (p) => !identical(p, last) && p['text'] == last['text'],
        );
        _tell();
        _send(res, {'ok': true});

      case ('POST', 'finish'):
        finished = true;
        _tell();
        _send(res, {'ok': true});

      // Back to editing after a run.
      case ('POST', 'reopen'):
        submitted = false;
        finished = false;
        progress.clear();
        _tell();
        _send(res, _state());

      case ('POST', 'stop'):
        _send(res, {'ok': true});
        await stop();

      default:
        _fail(res, 404, 'Not found.');
    }
  }
}

/// What the wizard needs to know about the project's git.
Future<Map<String, Object?>> projectFacts(Directory root) async {
  Future<String?> run(String cmd, List<String> args) async {
    try {
      final p = await Process.run(
        cmd,
        args,
        workingDirectory: root.path,
      ).timeout(const Duration(seconds: 5));
      return p.exitCode == 0 ? (p.stdout as String).trim() : null;
    } on Object {
      return null;
    }
  }

  final inside = await run('git', ['rev-parse', '--is-inside-work-tree']);
  final remote = inside == null
      ? null
      : await run('git', ['remote', 'get-url', 'origin']);
  // Only the name: a remote address can carry a password.
  final repo = remote == null
      ? null
      : RegExp(
          r'github\.com[:/]+([\w.-]+/[\w.-]+?)(?:\.git)?/?$',
        ).firstMatch(remote)?.group(1);
  return {
    'folder': root.absolute.uri.pathSegments.lastWhere(
      (s) => s.isNotEmpty && s != '.',
      orElse: () => '',
    ),
    'git': inside == 'true',
    'repo': repo,
    'branch': inside == null
        ? null
        : await run('git', ['branch', '--show-current']),
    'changes': inside == null
        ? 0
        : (await run('git', ['status', '--porcelain']) ?? '')
              .split('\n')
              .where((l) => l.isNotEmpty)
              .length,
    'gh': await run('gh', ['--version']) != null,
  };
}
