import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notes2hub/notes/sandbox_migration.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _id = 'art.zoomon.notes2hub';

const _plist = '''
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
	<key>NSWindow Frame Main</key>
	<string>0 0 10 10</string>
	<key>flutter.app_locale</key>
	<string>ko</string>
	<key>flutter.auto_sync</key>
	<true/>
	<key>flutter.drive_prompted</key>
	<false/>
	<key>flutter.gh_name</key>
	<string>A &amp; &lt;B&gt; &amp;lt;</string>
	<key>flutter.gh_user_id</key>
	<integer>42</integer>
	<key>flutter.empty</key>
	<string></string>
	<key>flutter.win_w</key>
	<real>400</real>
</dict></plist>
''';

void main() {
  late Directory home, old, target;
  late SharedPreferences prefs;

  setUp(() async {
    home = await Directory.systemTemp.createTemp('n2h_sandbox_');
    old = Directory('${home.path}/Library/Containers/$_id/Data/Library');
    target = Directory('${home.path}/Library/Application Support/Notes2Hub');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });
  tearDown(() => home.delete(recursive: true));

  void write(String path, String text) => File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(text);
  void oldApp() {
    write('${old.path}/Application Support/Notes2Hub/data/notes/a.md', 'note a');
    write('${old.path}/Application Support/Notes2Hub/data/.git/HEAD', 'ref: refs/heads/main');
    write('${old.path}/Application Support/Notes2Hub/drafts/b.md', 'draft b');
    write('${old.path}/Preferences/$_id.plist', 'binary');
  }

  SandboxMigration migration({Future<String> Function(File)? readPlist}) =>
      SandboxMigration(home: home.path, bundleId: _id, target: target, readPlist: readPlist ?? (_) async => _plist);
  String read(String path) => File('${target.path}/$path').readAsStringSync();

  test('copies notes, git history, drafts and settings, and keeps the old folder', () async {
    oldApp();
    expect(await migration().run(prefs), isTrue);
    expect(read('data/notes/a.md'), 'note a');
    expect(read('data/.git/HEAD'), 'ref: refs/heads/main');
    expect(read('drafts/b.md'), 'draft b');
    expect(prefs.getString('app_locale'), 'ko');
    expect(prefs.getBool('auto_sync'), isTrue);
    expect(prefs.getInt('gh_user_id'), 42);
    expect(prefs.getDouble('win_w'), 400);
    expect(File('${old.path}/Application Support/Notes2Hub/data/notes/a.md').existsSync(), isTrue);
    expect(Directory('${target.path}.migrating').existsSync(), isFalse);
  });

  test('runs once: notes deleted later do not come back', () async {
    oldApp();
    await migration().run(prefs);
    File('${target.path}/data/notes/a.md').deleteSync();
    File('${target.path}/drafts/b.md').deleteSync();
    expect(await migration().run(prefs), isFalse);
    expect(File('${target.path}/data/notes/a.md').existsSync(), isFalse);
  });

  test('a new install has nothing to move', () async {
    expect(await migration().run(prefs), isFalse);
    expect(target.existsSync(), isFalse);
  });

  test('never touches a folder that already has notes', () async {
    oldApp();
    write('${target.path}/data/notes/mine.md', 'mine');
    expect(await migration().run(prefs), isFalse);
    expect(read('data/notes/mine.md'), 'mine');
    expect(File('${target.path}/data/notes/a.md').existsSync(), isFalse);
    expect(prefs.getString('app_locale'), isNull);
  });

  test('a folder without notes is set aside, not deleted', () async {
    oldApp();
    write('${target.path}/cacert.pem', 'x');
    expect(await migration().run(prefs), isTrue);
    expect(read('data/notes/a.md'), 'note a');
    final aside = target.parent.listSync().where((e) => e.path.contains('.before-move-')).single;
    expect(File('${aside.path}/cacert.pem').existsSync(), isTrue);
  });

  test('a failure is thrown, leaves nothing half done, and the next start tries again', () async {
    oldApp();
    await expectLater(
      migration(readPlist: (_) async => throw const FileSystemException('Operation not permitted')).run(prefs),
      throwsA(isA<SandboxMigrationException>().having((e) => '$e', 'message', contains('지워지지 않았고'))),
    );
    expect(target.existsSync(), isFalse);
    write('${target.path}.migrating/data/notes/half.md', 'half'); // 복사하다 꺼진 흔적
    expect(await migration().run(prefs), isTrue);
    expect(File('${target.path}/data/notes/half.md').existsSync(), isFalse);
    expect(read('data/notes/a.md'), 'note a');
  });

  test('settings: only flutter.* keys, unescaped; existing values win', () async {
    final v = parseFlutterPrefs(_plist);
    expect(v.keys, isNot(contains('NSWindow Frame Main')));
    expect(v['gh_name'], 'A & <B> &lt;');
    expect(v['drive_prompted'], false);
    expect(v['empty'], '');
    expect(v['win_w'], isA<double>());
    await prefs.setString('app_locale', 'en');
    oldApp();
    await migration().run(prefs);
    expect(prefs.getString('app_locale'), 'en');
  });
}
