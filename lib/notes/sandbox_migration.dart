import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

/// macOS 앱 샌드박스를 끈 v0.7.0에서 예전 데이터를 옮긴다.
///
/// v0.6까지는 샌드박스 앱이라 메모와 설정이 `~/Library/Containers/<번들 ID>/Data/Library` 아래에 있었다.
/// 샌드박스를 끄면 `~/Library`를 쓰므로 그대로 두면 앱이 비어 보인다.
///
/// - 예전 폴더는 **지우지 않는다**(복사). 복사는 임시 폴더에 하고 끝나면 이름을 바꿔, 중간에 꺼져도 다음에 다시 한다.
/// - 실패하면 던진다. 빈 앱으로 시작하면 메모가 사라진 줄 알고, 새 데이터가 생겨 다시 옮길 수도 없다.
/// - 로그인 토큰은 샌드박스와 상관없는 로그인 키체인에 있어 옮기지 않는다.
class SandboxMigration {
  SandboxMigration({
    required this.home,
    required this.bundleId,
    required this.target,
    this.readPlist = _plutil,
  });

  final String home;
  final String bundleId;

  /// 지금 쓰는 앱 데이터 폴더 (`appDataDir()`).
  final Directory target;

  /// 설정 파일(바이너리 plist)을 XML 글로 읽는다.
  final Future<String> Function(File plist) readPlist;

  static const doneKey = 'sandbox_data_moved';

  String get _oldLibrary => p.join(home, 'Library', 'Containers', bundleId, 'Data', 'Library');

  /// 이번에 옮겼으면 true. 옮길 것이 없거나 이미 옮겼으면 false.
  Future<bool> run(SharedPreferences prefs) async {
    if (prefs.getBool(doneKey) ?? false) return false;
    try {
      final oldData = Directory(p.join(_oldLibrary, 'Application Support', p.basename(target.path)));
      final oldPrefs = File(p.join(_oldLibrary, 'Preferences', '$bundleId.plist'));
      final hasData = await oldData.exists(), hasPrefs = await oldPrefs.exists();
      // 새 위치에 이미 메모가 있으면 섞지 않는다.
      if ((!hasData && !hasPrefs) || await _hasNotes(target)) {
        await prefs.setBool(doneKey, true);
        return false;
      }
      if (hasPrefs) await _importPrefs(prefs, parseFlutterPrefs(await readPlist(oldPrefs)));
      if (hasData) await _copyData(oldData);
      await prefs.setBool(doneKey, true);
      return true;
    } catch (e) {
      throw SandboxMigrationException(_oldLibrary, e);
    }
  }

  static Future<bool> _hasNotes(Directory base) async {
    for (final sub in ['data/notes', 'drafts']) {
      final d = Directory(p.join(base.path, sub));
      if (await d.exists() && await d.list().any((e) => e.path.endsWith('.md'))) return true;
    }
    return false;
  }

  Future<void> _copyData(Directory from) async {
    final tmp = Directory('${target.path}.migrating');
    if (await tmp.exists()) await tmp.delete(recursive: true);
    await tmp.create(recursive: true);
    await for (final e in from.list(recursive: true, followLinks: false)) {
      final to = p.join(tmp.path, p.relative(e.path, from: from.path));
      if (e is Directory) {
        await Directory(to).create(recursive: true);
      } else if (e is File) {
        await Directory(p.dirname(to)).create(recursive: true);
        await e.copy(to);
      } else if (e is Link) {
        await Directory(p.dirname(to)).create(recursive: true);
        await Link(to).create(await e.target());
      }
    }
    // 메모가 없는 폴더(인증서 파일 등)가 이미 있으면 옆으로 치운다 — 지우지 않는다.
    if (await target.exists()) {
      await target.rename('${target.path}.before-move-${DateTime.now().millisecondsSinceEpoch}');
    }
    await tmp.rename(target.path);
  }

  static Future<void> _importPrefs(SharedPreferences prefs, Map<String, Object> old) async {
    for (final MapEntry(:key, :value) in old.entries) {
      if (prefs.containsKey(key)) continue;
      switch (value) {
        case final bool v:
          await prefs.setBool(key, v);
        case final int v:
          await prefs.setInt(key, v);
        case final double v:
          await prefs.setDouble(key, v);
        case final String v:
          await prefs.setString(key, v);
      }
    }
  }

  static Future<String> _plutil(File plist) async {
    final r = await Process.run('/usr/bin/plutil', ['-convert', 'xml1', '-o', '-', plist.path]);
    if (r.exitCode != 0) throw FileSystemException('plutil exited with ${r.exitCode}', plist.path);
    return r.stdout as String;
  }
}

/// shared_preferences가 쓴 항목(`flutter.` 접두어)만 읽는다. 이 앱은 문자열·참거짓·숫자만 저장한다.
Map<String, Object> parseFlutterPrefs(String xml) {
  final entry = RegExp(
    r'<key>flutter\.([^<]+)</key>\s*(?:<(true|false|string)\s*/>|<(string|integer|real)>([^<]*)</\3>)',
  );
  final out = <String, Object>{};
  for (final m in entry.allMatches(xml)) {
    final text = _unescape(m[4] ?? '');
    final Object? value = switch (m[2] ?? m[3]) {
      'true' => true,
      'false' => false,
      'integer' => int.tryParse(text),
      'real' => double.tryParse(text),
      _ => text,
    };
    if (value != null) out[_unescape(m[1]!)] = value;
  }
  return out;
}

String _unescape(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&amp;', '&');

class SandboxMigrationException implements Exception {
  const SandboxMigrationException(this.oldLibrary, this.cause);

  final String oldLibrary;
  final Object cause;

  @override
  String toString() =>
      '예전 버전의 메모를 새 위치로 옮기지 못했습니다. 메모는 지워지지 않았고 아래 폴더에 그대로 있습니다.\n'
      '앱을 다시 실행해 주세요. macOS가 다른 앱의 데이터에 접근할지 물으면 허용해 주세요.\n\n'
      'Could not move your notes from the previous version. Nothing was deleted; they are still in the folder below.\n'
      'Please open the app again, and allow access to app data if macOS asks.\n\n'
      '$oldLibrary\n\n$cause';
}
