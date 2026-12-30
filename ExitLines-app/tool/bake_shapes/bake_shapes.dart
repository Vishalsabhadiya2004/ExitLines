// Bakes the web shape library (shapes.js) into assets/shapes/shapes.json.
//
// Run from the app folder whenever shapes.js changes:
//   dart run tool/bake_shapes/bake_shapes.dart [path/to/shapes.js]
//
// Needs Chrome (set CHROME to its path if it is not found) and an internet
// connection for the Noto fonts used by the letter shapes.
import 'dart:convert';
import 'dart:io';

const _defaultSource = '../ExitLines-frontend/shapes.js';
const _output = 'assets/shapes/shapes.json';

const _chromePaths = [
  r'C:\Program Files\Google\Chrome\Application\chrome.exe',
  r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome',
];

Future<void> main(List<String> args) async {
  final source = File(args.isEmpty ? _defaultSource : args.first);
  if (!source.existsSync()) _fail('shapes.js not found at ${source.path}');

  final page = File('tool/bake_shapes/bake.html').absolute.uri;
  final url = page.replace(queryParameters: {'src': source.absolute.uri.toString()});

  final result = await Process.run(_findChrome(), [
    '--headless=new',
    '--disable-gpu',
    '--allow-file-access-from-files',
    '--virtual-time-budget=20000',
    '--dump-dom',
    url.toString(),
  ], stdoutEncoding: utf8);

  final match = RegExp(
    r'<script type="application/json" id="out">(.+?)</script>',
    dotAll: true,
  ).firstMatch(result.stdout as String);
  if (match == null) _fail('Chrome returned no shapes.\n${result.stderr}');

  final data = jsonDecode(match.group(1)!) as Map<String, dynamic>;
  File(_output)
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(data));
  stdout.writeln('Baked ${(data['shapes'] as List).length} shapes into $_output');
}

String _findChrome() {
  final fromEnv = Platform.environment['CHROME'];
  if (fromEnv != null) return fromEnv;
  return _chromePaths.firstWhere(
    (path) => File(path).existsSync(),
    orElse: () => _fail('Chrome not found. Set the CHROME environment variable.'),
  );
}

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
