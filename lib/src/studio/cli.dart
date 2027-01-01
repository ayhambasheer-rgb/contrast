// The command line of Contrast Studio: `dart run contrast:studio`.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'brand.dart';
import 'extract.dart';
import 'generate.dart';
import 'server.dart';

const _usage = '''
Contrast Studio: see the Contrast design system in your brand, and generate it.

  dart run contrast:studio                 open the wizard in the browser
      --port <n>                           a fixed port (default: any free one)
      --no-open                            print the address, open nothing
  dart run contrast:studio wait            wait until Generate is pressed, then
                                           print the brand and the plan as JSON
  dart run contrast:studio set '<json>'    change the open wizard, for example
                                           '{"accent":"#0A7C66"}'
  dart run contrast:studio progress <doing|done|failed> "<text>" [https://link]
                                           show a step in the wizard
  dart run contrast:studio finish          say in the wizard that all is ready
  dart run contrast:studio generate        write the design system into this
                                           project, from the wizard or from
                                           design/brand.json
  dart run contrast:studio scan            print the brand found in this project
  dart run contrast:studio stop            close the wizard

  --dir <folder>                           another project folder''';

/// Runs the Studio; the exit code.
Future<int> runStudio(List<String> args) async {
  final rest = [...args];
  String? option(String name) {
    final i = rest.indexOf(name);
    if (i < 0 || i + 1 >= rest.length) return null;
    final v = rest[i + 1];
    rest.removeRange(i, i + 2);
    return v;
  }

  final root = Directory(option('--dir') ?? Directory.current.path).absolute;
  final port = int.tryParse(option('--port') ?? '') ?? 0;
  final open = !rest.remove('--no-open');
  final command = rest.isEmpty ? 'open' : rest.removeAt(0);
  try {
    switch (command) {
      case 'open':
        return await _open(root, port, open);
      case 'wait':
        stdout.writeln(
          const JsonEncoder.withIndent(
            '  ',
          ).convert(await _call(root, 'GET', 'wait', patient: true)),
        );
        return 0;
      case 'set':
        final patch = jsonDecode(rest.isEmpty ? '{}' : rest.first);
        if (patch is! Map<String, Object?>) throw const FormatException();
        await _call(root, 'POST', 'brand', body: patch);
        return 0;
      case 'progress':
        if (rest.length < 2) break;
        await _call(
          root,
          'POST',
          'progress',
          body: {
            'state': rest[0],
            'text': rest[1],
            if (rest.length > 2) 'url': rest[2],
          },
        );
        return 0;
      case 'finish':
        await _call(root, 'POST', 'finish', body: {});
        return 0;
      case 'generate':
        return await _generate(root);
      case 'scan':
        stdout.writeln(
          const JsonEncoder.withIndent(
            '  ',
          ).convert(fromProject(root).toJson()),
        );
        return 0;
      case 'stop':
        await _call(root, 'POST', 'stop');
        return 0;
      case 'help' || '--help' || '-h':
        stdout.writeln(_usage);
        return 0;
    }
  } on StudioException catch (e) {
    stderr.writeln(e.message);
    return 1;
  } on FormatException {
    stderr.writeln('That is not valid JSON.');
    return 64;
  }
  stderr.writeln(_usage);
  return 64;
}

/// The Studio's own files: inside the package, wherever pub put it.
Future<Directory> studioHome() async {
  final at = await Isolate.resolvePackageUri(
    Uri.parse('package:contrast/src/studio/cli.dart'),
  );
  final file = at == null
      // `dart <path>/bin/studio.dart`, without resolving packages.
      ? File.fromUri(Platform.script.resolve('../lib/src/studio/cli.dart'))
      : File.fromUri(at);
  if (!file.existsSync()) {
    throw const StudioException('Contrast Studio could not find its files.');
  }
  return file.parent;
}

/// Contrast's own values.
Map<String, Object?> readTokens(Directory home) =>
    jsonDecode(File('${home.path}/data/tokens.json').readAsStringSync())
        as Map<String, Object?>;

Future<int> _open(Directory root, int port, bool open) async {
  if (!File('${root.path}/pubspec.yaml').existsSync()) {
    throw const StudioException(
      'Run this in a Flutter project (there is no pubspec.yaml here).',
    );
  }
  final home = await studioHome();
  final server = StudioServer(
    root: root,
    tokens: readTokens(home),
    web: Directory('${home.path}/web'),
  );
  try {
    await server.start(port: port);
  } on SocketException {
    throw StudioException('Port $port is in use. Leave --port out.');
  }
  stdout
    ..writeln('Contrast Studio is open at ${server.address}')
    ..writeln('It runs on this computer only. Press Ctrl+C to close it.');
  if (open) await _browse(server.address);
  final signals = [
    ProcessSignal.sigint.watch().listen((_) => server.stop()),
    if (!Platform.isWindows)
      ProcessSignal.sigterm.watch().listen((_) => server.stop()),
  ];
  await server.closed;
  for (final s in signals) {
    unawaited(s.cancel());
  }
  return 0;
}

Future<void> _browse(Uri url) async {
  final (cmd, args) = switch (Platform.operatingSystem) {
    'macos' => ('open', ['$url']),
    'windows' => ('rundll32', ['url.dll,FileProtocolHandler', '$url']),
    _ => ('xdg-open', ['$url']),
  };
  try {
    await Process.start(cmd, args, mode: ProcessStartMode.detached);
  } on ProcessException {
    stdout.writeln('Open the address above in your browser.');
  }
}

Future<int> _generate(Directory root) async {
  final home = await studioHome();
  final draft = File('${sessionDir(root).path}/brand.json');
  final kept = File('${root.path}/design/brand.json');
  final source = draft.existsSync() ? draft : kept;
  if (!source.existsSync()) {
    throw const StudioException(
      'There is no brand yet. Run dart run contrast:studio first.',
    );
  }
  final json = jsonDecode(source.readAsStringSync());
  if (json is! Map<String, Object?>) throw const FormatException();
  final result = await generate(
    root: root,
    brand: Brand.fromJson(json),
    tokens: readTokens(home),
    template: (n) => File('${home.path}/templates/$n.txt').readAsStringSync(),
    draft: sessionDir(root),
  );
  // From here on design/brand.json is the brand.
  for (final name in ['brand.json', 'logo.png', 'logo.svg']) {
    final f = File('${sessionDir(root).path}/$name');
    if (f.existsSync()) f.deleteSync();
  }
  await Process.run(Platform.resolvedExecutable, [
    'format',
    for (final f in result.files)
      if (f.endsWith('.dart')) '${root.path}/$f',
  ]);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(result.toJson()));
  return 0;
}

/// Talks to the wizard that is open for [root].
Future<Map<String, Object?>> _call(
  Directory root,
  String method,
  String path, {
  Map<String, Object?>? body,
  bool patient = false,
}) async {
  const closed = StudioException(
    'The wizard is not open. Start it with dart run contrast:studio.',
  );
  final f = File('${sessionDir(root).path}/session.json');
  if (!f.existsSync()) throw closed;
  final s = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
  final client = HttpClient();
  try {
    final req = await client.openUrl(
      method,
      Uri.parse('http://127.0.0.1:${s['port']}/api/$path'),
    );
    req.headers.set('x-studio-token', '${s['token']}');
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
    }
    final res = patient
        ? await req.close()
        : await req.close().timeout(const Duration(seconds: 20));
    final j = jsonDecode(await utf8.decodeStream(res)) as Map<String, Object?>;
    if (res.statusCode != 200) throw StudioException('${j['error']}');
    return j;
  } on SocketException {
    throw closed;
  } on HttpException {
    throw closed;
  } finally {
    client.close();
  }
}
