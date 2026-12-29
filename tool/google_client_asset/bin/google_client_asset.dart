// From jejezz/application-release-templates common/google_client_asset.
//
// 에셋 변환기: Google 로그인 값을 assets/config/google_clients.json 에 넣는다 (GOOGLE_DRIVE_SYNC.md 5절).
// `flutter run`·`build`·Gradle·Xcode·Visual Studio 모두 에셋을 만들 때 이것을 부르므로 빌드 옵션이 필요 없다.
// https://docs.flutter.dev/ui/assets/asset-transformation
//
// 여러 앱이 이 파일을 똑같이 쓴다. 앱마다 다른 이름은 pubspec.yaml 의 args 로 받는다: --prefix=MYAPP_GOOGLE_
//
// 값을 찾는 순서: 프로젝트의 dart_defines.local.json → 환경 변수 DART_DEFINES_LOCAL_JSON(CI) → 비공개 저장소.
// 비공개 저장소에서 받은 것은 dart_defines.local.json 으로 남긴다. 값은 화면에 출력하지 않는다.
// 메시지는 영어로 쓴다. Windows의 Flutter가 변환기 출력을 시스템 코드페이지로 읽어 한글이 깨진다.
// 값이 없으면 release·profile 빌드는 멈춘다. debug(시험 포함)는 값 없이 계속한다.

import 'dart:convert';
import 'dart:io';

const _fileName = 'dart_defines.local.json';

/// 비공개 저장소의 이름. 주인은 앱 저장소(origin)와 같다. 그 안의 폴더 이름은 앱 저장소의 이름이다.
const _store = 'app-build-secrets';

const _names = ['CLIENT_ID', 'CLIENT_SECRET', 'DEVICE_CLIENT_ID', 'DEVICE_CLIENT_SECRET'];

/// 비어 있으면 안 되는 값. 모든 플랫폼이 기기용 클라이언트 하나를 쓰는 앱은 DEVICE_ 두 개만 남긴다.
const _required = _names;

Future<void> main(List<String> args) async {
  String option(String name) =>
      args.firstWhere((a) => a.startsWith('--$name='), orElse: () => '').replaceFirst('--$name=', '');
  final output = option('output');
  final prefix = option('prefix');
  if (output.isEmpty || prefix.isEmpty) {
    stderr.writeln('google_client_asset needs args: ["--prefix=MYAPP_GOOGLE_"] in pubspec.yaml.');
    exitCode = 2;
    return;
  }

  final env = Platform.environment;
  Map<String, String> values = const {};
  try {
    values = _parse(await _read(env), prefix);
  } on _Missing catch (e) {
    stderr.writeln('Google sign-in values are missing: ${e.reason}\n'
        '  To build without them, set the environment variable GOOGLE_CLIENT_OPTIONAL=1.');
    if (env['FLUTTER_BUILD_MODE'] != 'debug' && env['GOOGLE_CLIENT_OPTIONAL'] != '1') {
      exitCode = 1;
      return;
    }
  }
  File(output).writeAsStringSync(jsonEncode(values));
  // 값 파일이 바뀌거나 없으면 다음 빌드 때 다시 부르게 한다. 상대 경로는 프로젝트 폴더 기준이다.
  File('$output.d').writeAsStringSync('google_clients.json: $_fileName');
}

class _Missing implements Exception {
  const _Missing(this.reason);
  final String reason;
}

Future<String> _read(Map<String, String> env) async {
  final file = File(_fileName);
  if (file.existsSync()) return file.readAsStringSync();
  final fromEnv = env['DART_DEFINES_LOCAL_JSON'] ?? '';
  if (fromEnv.trim().isNotEmpty) return fromEnv;
  return _fetch(file);
}

Map<String, String> _parse(String text, String prefix) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    // 원문을 싣지 않는다. 값이 들어 있을 수 있다.
    throw const _Missing('$_fileName is not valid JSON');
  }
  if (json is! Map) throw const _Missing('$_fileName is not valid JSON');
  final values = {for (final name in _names) name: '${json['$prefix$name'] ?? ''}'.trim()};
  for (final name in _required) {
    if (values[name]!.isEmpty) throw _Missing('$prefix$name is empty');
  }
  return values;
}

/// 앱 저장소와 같은 주인·같은 인증으로 비공개 저장소를 받는다. 앱을 clone한 PC면 대개 따로 로그인할 것이 없다.
Future<String> _fetch(File file) async {
  final Directory temp = Directory.systemTemp.createTempSync('google_client_asset');
  try {
    final origin = await Process.run('git', ['remote', 'get-url', 'origin']);
    // https://github.com/<주인>/<앱>.git 과 git@github.com:<주인>/<앱>.git 모두 마지막 칸이 앱 이름이다.
    final match = RegExp(r'^(.+/)([^/]+?)(?:\.git)?/?$').firstMatch('${origin.stdout}'.trim());
    if (origin.exitCode != 0 || match == null) throw const _Missing('this project has no git remote named origin');
    final app = match[2]!;

    final result = await Process.run(
      'git',
      [
        '-c', 'http.lowSpeedLimit=1', '-c', 'http.lowSpeedTime=15', //
        'clone', '--quiet', '--depth=1', '${match[1]}$_store.git', '${temp.path}/store',
      ],
      // 빌드 중에는 답할 사람이 없으므로 묻지 않고 실패하게 한다.
      environment: {
        'GIT_TERMINAL_PROMPT': '0',
        'GCM_INTERACTIVE': 'never',
        'GIT_SSH_COMMAND': 'ssh -oBatchMode=yes -oConnectTimeout=15',
      },
    );
    if (result.exitCode != 0) throw const _Missing('could not clone $_store (check the network and the GitHub login)');
    final stored = File('${temp.path}/store/$app/$_fileName');
    if (!stored.existsSync()) throw _Missing('$_store has no $app/$_fileName');
    // 두 빌드가 함께 받아도 반쯤 쓴 파일을 읽지 않도록 다 쓴 뒤에 이름을 바꾼다.
    final part = File('${file.path}.$pid.part');
    stored.copySync(part.path);
    if (!Platform.isWindows) Process.runSync('chmod', ['600', part.path]);
    part.renameSync(file.path);
    return file.readAsStringSync();
  } on ProcessException {
    throw const _Missing('could not run git');
  } finally {
    temp.deleteSync(recursive: true);
  }
}
