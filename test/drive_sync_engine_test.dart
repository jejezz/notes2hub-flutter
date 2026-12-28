import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notes2hub/drive/drive_sync_engine.dart';
import 'package:notes2hub/notes/note.dart';
import 'package:notes2hub/sync/data_format.dart';

import 'fake_drive.dart';

/// 기기 하나: 자기 폴더와 기준 상태를 가진 엔진.
class Device {
  Device(this.drive, this.name, {String version = '0.7.0'})
    : root = Directory.systemTemp.createTempSync('n2h-drive-$name') {
    engine = DriveSyncEngine(
      dir: Directory('${root.path}/data'),
      stateFile: File('${root.path}/state.json'),
      api: drive.api(),
      appVersion: version,
    );
  }

  final FakeDrive drive;
  final String name;
  final Directory root;
  late final DriveSyncEngine engine;

  File file(String rel) => File('${root.path}/data/$rel');
  void write(String id, String text) => file('notes/$id.md')
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
  String? read(String id) => file('notes/$id.md').existsSync() ? file('notes/$id.md').readAsStringSync() : null;
  List<String> get names =>
      [for (final f in Directory('${root.path}/data/notes').listSync()) f.uri.pathSegments.last]..sort();

  Future<void> connect() async => expect((await engine.connect()).error, isNull);
  Future<dynamic> sync() => engine.sync(deviceLabel: name);
}

void main() {
  late FakeDrive drive;
  late Device a, b;

  setUp(() async {
    drive = FakeDrive();
    a = Device(drive, 'A');
    b = Device(drive, 'B');
    await a.connect();
  });
  tearDown(() {
    for (final d in [a, b]) {
      d.root.deleteSync(recursive: true);
    }
  });

  Future<void> both(String id, String text) async {
    a.write(id, text);
    expect((await a.sync()).ok, isTrue);
    await b.connect();
    expect((await b.sync()).ok, isTrue);
    expect(b.read(id), text);
  }

  test('notes and assets travel between devices; edits and deletions follow', () async {
    a.file('assets/p.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync([0, 13, 10, 255, 45, 45]);
    await both('n1', '한글 메모');
    expect(b.file('assets/p.png').readAsBytesSync(), [0, 13, 10, 255, 45, 45], reason: '이미지는 바이트 그대로');

    b.write('n1', 'edited');
    expect((await b.sync()).conflictCopies, 0);
    expect((await a.engine.pull()).integrated, isTrue);
    expect(a.read('n1'), 'edited');

    a.file('notes/n1.md').deleteSync();
    await a.sync();
    expect(drive.note('n1'), isNull);
    expect(drive.entries.values.any((e) => e.name == 'n1.md' && e.trashed), isTrue, reason: '휴지통이라 되살릴 수 있다');
    await b.sync();
    expect(b.read('n1'), isNull);
    expect((await b.engine.status()).isClean, isTrue);
  });

  test('both edited: remote keeps the file, local becomes a conflict copy that is uploaded', () async {
    await both('n1', 'base');
    a.write('n1', 'from A');
    b.write('n1', 'from B');
    await a.sync();
    final r = await b.sync();
    expect(r.conflictCopies, 1);
    expect(b.read('n1'), 'from A');
    final copy = b.names.firstWhere((n) => n != 'n1.md');
    expect(b.file('notes/$copy').readAsStringSync(), contains('from B (충돌 B'));
    expect(drive.notes.length, 2);
    await a.sync();
    expect(a.names, b.names);
  });

  test('edit beats deletion in both directions', () async {
    await both('n1', 'base');
    a.file('notes/n1.md').deleteSync();
    b.write('n1', 'kept');
    await a.sync();
    await b.sync();
    expect(drive.note('n1')!.text, 'kept');

    await a.sync();
    a.write('n1', 'kept again');
    b.file('notes/n1.md').deleteSync();
    await a.sync();
    await b.sync();
    expect(b.read('n1'), 'kept again');
  });

  test('pull never uploads and reports that a sync is needed', () async {
    await both('n1', 'base');
    a.write('n1', 'from A');
    a.write('n2', 'new');
    await a.sync();
    b.write('n1', 'from B');
    final before = drive.calls.length;
    final r = await b.engine.pull();
    expect(r.needsSync, isTrue);
    expect(b.read('n1'), 'from B');
    expect(b.read('n2'), 'new');
    expect(drive.calls.skip(before).where((c) => !c.startsWith('GET')), isEmpty);
  });

  test('trashing the whole Drive folder never deletes local notes; they are uploaded again', () async {
    await both('n1', 'precious');
    drive.role('root').trashed = true;
    expect((await b.engine.pull()).ok, isTrue);
    expect(b.read('n1'), 'precious');
    expect((await b.sync()).ok, isTrue);
    expect(b.read('n1'), 'precious');
    expect(drive.note('n1')!.text, 'precious');
    await a.sync();
    expect(a.read('n1'), 'precious');
    expect(drive.notes.length, 1);
  });

  test('trashing only the notes folder is recovered the same way', () async {
    await both('n1', 'precious');
    drive.role('notes').trashed = true;
    await b.sync();
    expect(b.read('n1'), 'precious');
    expect(drive.note('n1')!.text, 'precious');
  });

  test('switching to another account keeps local notes and uploads them there', () async {
    await both('n1', 'mine');
    final other = FakeDrive()..userId = 'u2';
    final moved = DriveSyncEngine(
      dir: a.engine.dir, stateFile: a.engine.stateFile, api: other.api(), appVersion: '0.7.0');
    await moved.connect();
    await moved.sync(deviceLabel: 'A');
    expect(a.read('n1'), 'mine');
    expect(other.note('n1')!.text, 'mine');
  });

  test('another device uploading between listing and writing is not overwritten', () async {
    await both('n1', 'base');
    b.write('n1', 'from B');
    var raced = false;
    drive.before = (req) {
      // 목록을 본 뒤, 올리기 직전의 확인 요청이 오기 전에 A가 끼어든다.
      if (!raced && req.method == 'GET' && req.url.path == '/drive/v3/files/${drive.note('n1')!.id}') {
        raced = true;
        drive.note('n1')!.revisions.add('from A'.codeUnits);
      }
    };
    final r = await b.sync();
    expect(raced, isTrue);
    expect(r.conflictCopies, 1);
    expect(b.read('n1'), 'from A');
    expect(drive.notes.length, 2);
  });

  test('saving while a download is in flight does not lose the save', () async {
    await both('n1', 'base');
    a.write('n1', 'from A');
    await a.sync();
    drive.before = (req) {
      if (req.url.queryParameters['alt'] == 'media' && b.read('n1') == 'base') b.write('n1', 'typed meanwhile');
    };
    await b.sync();
    expect([for (final n in b.names) b.file('notes/$n').readAsStringSync()].join('|'), contains('typed meanwhile'));
    expect(b.read('n1'), 'from A');
  });

  test('duplicates from two first uploads are folded; different text survives as a copy', () async {
    await both('n1', 'one');
    final folder = drive.role('notes').id;
    drive.add('n1.md', parent: folder, text: 'one');
    drive.add('n1.md', parent: folder, text: 'two');
    await b.sync();
    expect(drive.notes.where((e) => e.name == 'n1.md').length, 1);
    expect(drive.notes.map((e) => e.text).join('|'), contains('two (충돌'));
  });

  test('CRLF checkout (Windows git) counts as the same note', () async {
    await both('n1', 'l1\nl2\n');
    b.write('n1', 'l1\r\nl2\r\n');
    expect((await b.engine.status()).isClean, isTrue);
    b.write('n1', 'l1\r\nl2 changed\r\n');
    await b.sync();
    expect(drive.note('n1')!.text, 'l1\nl2 changed\n');
  });

  test('an interrupted first upload resumes without duplicates', () async {
    for (var i = 0; i < 30; i++) {
      a.write('n$i', 'note $i');
    }
    var uploads = 0;
    drive.before = (req) {
      if (req.url.path.startsWith('/upload/') && ++uploads > 10) drive.offline = true;
    };
    final r = await a.sync();
    expect(r.offline, isTrue);
    drive
      ..before = null
      ..offline = false;
    expect((await a.sync()).ok, isTrue);
    expect(drive.notes.length, 30);
    expect((await a.engine.status()).isClean, isTrue);
  });

  test('unsafe names in Drive are ignored', () async {
    drive.add('../../evil.md', parent: drive.role('notes').id, text: 'x');
    drive.add(r'..\evil.md', parent: drive.role('notes').id, text: 'x');
    await a.sync();
    expect(Directory('${a.root.path}/data/notes').existsSync() ? a.names : [], isEmpty);
    expect(File('${a.root.path}/evil.md').existsSync(), isFalse);
  });

  test('history comes from Drive revisions', () async {
    a.write('n1', 'v1');
    await a.sync();
    a.write('n1', 'v2');
    await a.sync();
    final h = await a.engine.history('n1');
    expect(h.length, 2);
    expect(await a.engine.versionContent(h.first.sha, 'n1'), 'v2');
    expect(await a.engine.versionContent(h.last.sha, 'n1'), 'v1');
  });

  group('versions', () {
    test('the manifest records format and app version, and the version only goes up', () async {
      expect(drive.role('manifest').props, containsPair('app', '0.7.0'));
      expect(drive.role('manifest').props, containsPair('format', '$kDataFormat'));
      final newer = Device(drive, 'N', version: '0.10.0');
      addTearDown(() => newer.root.deleteSync(recursive: true));
      await newer.connect();
      expect(drive.role('manifest').props['app'], '0.10.0');
      await a.sync();
      expect(drive.role('manifest').props['app'], '0.10.0');
    });

    test('a newer data format blocks reading and writing', () async {
      await both('n1', 'base');
      a.write('n1', 'from A');
      await a.sync();
      b.write('n2', 'local');
      drive.role('manifest').props.addAll({'format': '${kDataFormat + 1}', 'app': '2.0.0'});
      final before = drive.calls.length;
      for (final r in [await b.sync(), await b.engine.pull(), await b.engine.connect()]) {
        expect(r.updateRequired, '2.0.0');
      }
      expect(b.read('n1'), 'base');
      expect(drive.calls.skip(before).where((c) => !c.startsWith('GET')), isEmpty);
    });

    test('compareVersions is numeric', () {
      expect(compareVersions('0.10.0', '0.9.9'), greaterThan(0));
      expect(compareVersions('1.0.0+5', '1.0.0'), 0);
      expect(compareVersions('', '0.1.0'), lessThan(0));
    });

    test('unknown frontmatter written by a newer app survives an edit', () {
      const raw = '---\nid: x\ncreated: 2026-01-01T00:00:00.000Z\nupdated: 2026-01-01T00:00:00.000Z\n'
          'color: red\ntags:\n  - a\n  id: nested\n---\nbody';
      final n = Note.parse(raw, fallbackId: 'f', fallbackTime: DateTime(2026));
      expect(n.id, 'x');
      expect(n.copyWith(body: 'body').serialize(), raw);
    });
  });
}
