import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:git2dart/git2dart.dart' as git;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notes2hub/auth/token_store.dart';
import 'package:notes2hub/drive/drive_sync_engine.dart';
import 'package:notes2hub/drive/google_auth.dart';
import 'package:notes2hub/github/github_api.dart';
import 'package:notes2hub/l10n/app_localizations.dart';
import 'package:notes2hub/notes/note.dart';
import 'package:notes2hub/notes/note_store.dart';
import 'package:notes2hub/notes/notes_controller.dart';
import 'package:notes2hub/platform_kind.dart';
import 'package:notes2hub/screens/drive_dialog.dart';
import 'package:notes2hub/screens/settings_dialog.dart';
import 'package:notes2hub/settings/app_settings.dart';
import 'package:notes2hub/sync/data_format.dart';
import 'package:notes2hub/sync/libgit2_engine.dart';
import 'package:notes2hub/sync/sync_models.dart';
import 'package:notes2hub/sync/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_drive.dart';
import 'fakes.dart';

/// GitHub REST: 파일 쓰기는 실제 bare 저장소에 커밋한다. 보관(archive)하면 쓰기를 거절한다.
class FakeGitHub {
  FakeGitHub(this.origin, this.work);
  final String origin;
  final Directory work;
  bool down = false;
  bool archived = false;
  bool canArchive = true;
  final files = <String, String>{};

  GitHubApi api(String token) => GitHubApi(token, client: MockClient((req) async {
    final path = req.url.path;
    if (path == '/user') return http.Response('{"login":"octo","id":7,"name":"Octo"}', 200);
    if (path.endsWith('/topics')) return http.Response('{"names":["notes2hub"]}', 200);
    if (down) return http.Response('{"message":"Unavailable"}', 503);
    if (path.contains('/contents/')) {
      final file = path.split('/contents/').last;
      if (req.method == 'GET') {
        final t = files[file];
        return t == null
            ? http.Response('{"message":"Not Found"}', 404)
            : http.Response(jsonEncode({'sha': 's', 'content': '${base64.encode(utf8.encode(t))}\n'}), 200);
      }
      if (archived) return http.Response('{"message":"Repository was archived"}', 403);
      final text = utf8.decode(base64.decode((jsonDecode(req.body) as Map)['content'] as String));
      files[file] = text;
      await _commit(file, text);
      return http.Response('{}', 201);
    }
    if (req.method == 'PATCH') {
      if (!canArchive) return http.Response('{"message":"Must have admin rights"}', 403);
      archived = true;
      return http.Response('{}', 200);
    }
    return http.Response('[]', 200);
  }));

  Future<void> _commit(String file, String text) async {
    final e = LibGit2Engine(dir: work);
    expect((await e.connect(remoteUrl: origin, token: '')).ok, isTrue);
    expect((await e.pull(token: '')).ok, isTrue);
    File('${work.path}/$file')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
    final repo = git.Repository.open(work.path);
    repo.index
      ..add(file)
      ..write();
    final sig = git.Signature.create(name: 'gh', email: 'gh@x');
    git.Commit.create(
      repo: repo, updateRef: 'HEAD', author: sig, committer: sig, message: 'put $file',
      tree: git.Tree.lookup(repo: repo, oid: repo.index.writeTree()),
      parents: [git.Commit.lookup(repo: repo, oid: repo.head.target)],
    );
    repo.free();
    final r = await e.sync(token: '', identity: const GitIdentity(name: 'gh', email: 'gh@x'), deviceLabel: 'gh');
    expect(r.ok, isTrue, reason: r.error);
  }
}

class Pc {
  Pc(this.tmp, this.name, this.gh, this.drive);
  final Directory tmp;
  final String name;
  final FakeGitHub gh;
  final FakeDrive drive;
  late final data = Directory('${tmp.path}/$name/data');
  late final git = LibGit2Engine(dir: data);
  final gitTokens = MemoryTokenStore(), googleTokens = MemoryTokenStore();
  late NotesController notes;
  late SyncService sync;
  late SharedPreferences prefs;

  Future<void> start() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    await open();
  }

  /// 앱을 켠다 (설정은 유지).
  Future<void> open() async {
    notes = NotesController(NoteStore(
      notesDir: Directory('${data.path}/notes'), draftsDir: Directory('${tmp.path}/$name/drafts')));
    await notes.load();
    final auth = GoogleAuth(
      clientId: 'c', clientSecret: 's', tokens: googleTokens,
      client: MockClient((_) async => http.Response('{"access_token":"at","expires_in":3600,"refresh_token":"rt"}', 200)));
    sync = SyncService(
      prefs: prefs, tokens: gitTokens, engine: git, notes: notes, apiFactory: gh.api, deviceLabel: name,
      pullInterval: const Duration(hours: 1),
      drive: DriveBackend(auth: auth, engine: DriveSyncEngine(
        dir: data, stateFile: File('${tmp.path}/$name/drive.json'), api: drive.api(), appVersion: '0.7.0')),
    );
    await sync.init();
  }

  Future<void> github(String origin) async {
    await sync.loginWithToken('t');
    await sync.connectRepo(GitHubRepo(fullName: 'octo/notes', cloneUrl: origin, isPrivate: true));
    expect(sync.error, isNull);
  }

  Future<void> google() async => expect(
    await sync.signInGoogle(donePage: 'ok', openBrowser: (u) async {
      final q = u.queryParameters;
      await http.get(Uri.parse(q['redirect_uri']!).replace(queryParameters: {'state': q['state'], 'code': 'c'}));
    }),
    isTrue,
  );

  Future<String> add(String text) async => notes.capture(text);
  Future<void> edit(String id, String text) async {
    notes.edit(id, text);
    await notes.save(id);
  }

  List<String> get bodies => [
    for (final f in Directory('${data.path}/notes').listSync().whereType<File>())
      Note.parse(f.readAsStringSync(), fallbackId: 'x', fallbackTime: DateTime(2026)).body.trim(),
  ]..sort();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('migration', () {
    late Directory tmp;
    late String origin;
    late FakeGitHub gh;
    late FakeDrive drive;
    late Pc a, b;
    late String shared;

    setUp(() async {
      HttpOverrides.global = null; // 로그인 되돌아오기는 실제 loopback을 쓴다
      tmp = Directory.systemTemp.createTempSync('n2h-move');
      origin = '${tmp.path}/origin.git';
      git.Repository.init(path: origin, bare: true, initialHead: 'main').free();
      gh = FakeGitHub(origin, Directory('${tmp.path}/gh'));
      drive = FakeDrive();
      a = Pc(tmp, 'A', gh, drive);
      b = Pc(tmp, 'B', gh, drive);
      await a.start();
      await b.start();
      await a.github(origin);
      shared = await a.add('shared note');
      await a.sync.sync();
      await b.github(origin);
      expect(b.bodies, ['shared note']);
    });
    tearDown(() async {
      a.sync.dispose();
      b.sync.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      try {
        tmp.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows: libgit2가 늦게 놓는 파일이 있을 수 있다.
      }
    });

    Future<void> moveA({bool archive = true}) async {
      await a.google();
      await a.sync.migrateToDrive(archive: archive);
    }

    test('first device: everything is uploaded, GitHub is marked and archived, credentials are dropped', () async {
      await b.add('only pushed by B');
      await b.sync.sync();
      await moveA();
      expect(a.sync.driveActive, isTrue);
      expect(a.bodies, ['only pushed by B', 'shared note']);
      expect(drive.notes.length, 2);
      expect(gh.archived, isTrue);
      final m = MoveMarker.decode(gh.files[MoveMarker.path])!;
      expect(m.driveFolder, drive.role('root').id);
      expect(m.appVersion, '0.7.0');
      expect(gh.files[MoveMarker.path], isNot(contains('jane@')));
      expect(a.sync.handoffPending, isFalse);
      expect(await a.gitTokens.read(), isNull);
      expect(a.sync.connected, isTrue);

      // 예전 앱이 보는 안내: 북마크 + 이미 지난 알람.
      final notice = Note.parse(gh.files[MoveMarker.noticePath]!, fallbackId: '', fallbackTime: DateTime(2000));
      expect(notice.bookmarked, isTrue);
      expect(notice.remindAt!.isAfter(DateTime.now()), isFalse);
      // 옮기기 전의 git 기록도 이어서 보인다.
      expect((await a.sync.history(shared)).map((v) => v.message), contains(startsWith('sync:')));
    });

    test('second device: stops using GitHub, then joins without false conflicts and keeps its own changes', () async {
      await moveA();
      await a.edit(shared, 'shared note edited on Drive');
      await a.sync.sync();
      await b.add('offline work on B'); // B는 아직 모른다
      await b.sync.sync();
      expect(b.sync.migrationRequired, isTrue);
      expect(b.notes.noteById(MoveMarker.noticeId), isNull, reason: '새 앱은 안내 메모를 보이지 않는다');

      final head = await b.git.remoteHead();
      await b.add('second one');
      await b.sync.sync(); // 막혀 있어야 한다
      expect(await b.git.remoteHead(), head);

      await b.google();
      await b.sync.migrateToDrive(archive: false);
      expect(b.bodies, ['offline work on B', 'second one', 'shared note edited on Drive']);
      expect(b.sync.migrationRequired, isFalse);
      expect(b.sync.repoUrl, isNull);
      await a.sync.sync();
      expect(a.bodies, b.bodies);
      expect(drive.notes.length, 3);
    });

    test('second device: a note deleted on Drive after the move disappears; a real conflict makes one copy', () async {
      final gone = await a.add('to be deleted');
      await a.sync.sync();
      await b.sync.autoPull();
      expect(b.bodies.length, 2);
      await moveA();
      await a.notes.delete(gone);
      await a.notes.purge(gone);
      await a.edit(shared, 'A version');
      await a.sync.sync();
      await b.edit(shared, 'B version');
      await b.sync.sync();
      await b.google();
      await b.sync.migrateToDrive(archive: false);
      expect(b.bodies.length, 2);
      expect(b.bodies.first, 'A version');
      expect(b.bodies.last, startsWith('B version (충돌 B'));
    });

    test('a restarted app remembers that the move is required, without network', () async {
      await moveA();
      await b.sync.autoPull();
      expect(b.sync.migrationRequired, isTrue);
      b.sync.dispose();
      await b.open();
      expect(b.sync.migrationRequired, isTrue);
    });

    test('signing in to another Google account is caught before anything is deleted or uploaded', () async {
      await moveA();
      await b.sync.autoPull();
      drive
        ..userId = 'u2'
        ..email = 'other@gmail.com';
      final mine = Map.of(drive.entries);
      drive.entries.clear();
      await b.google();
      await expectLater(b.sync.migrateToDrive(archive: false),
          throwsA(isA<WrongDriveAccountException>().having((e) => e.expected, 'hint', 'j***@gmail.com')));
      expect(b.bodies, contains('shared note'));
      expect(drive.entries, isEmpty);
      expect(b.sync.driveActive, isFalse);

      // 그래도 이 계정으로 계속하면 로컬 메모를 모두 올린다.
      await b.sync.migrateToDrive(archive: false, acceptOtherAccount: true);
      expect(b.bodies, contains('shared note'));
      expect(drive.notes.map((e) => e.text).join(), contains('shared note'));
      expect(mine, isNotEmpty);
    });

    test('Drive failing midway leaves GitHub sync in place and a retry finishes', () async {
      await a.google();
      drive.before = (req) {
        if (req.url.path.startsWith('/upload/')) drive.offline = true;
      };
      await expectLater(a.sync.migrateToDrive(archive: true), throwsA(isA<SyncException>()));
      expect(a.sync.driveActive, isFalse);
      expect(a.sync.connected, isTrue);
      expect(gh.files, isEmpty);
      drive
        ..before = null
        ..offline = false;
      await a.sync.migrateToDrive(archive: true);
      expect(drive.notes.length, 1);
      expect(gh.files, contains(MoveMarker.path));
    });

    test('GitHub being down after the upload: Drive is used at once and the mark is retried', () async {
      gh.down = true;
      await moveA();
      expect(a.sync.driveActive, isTrue);
      expect(a.sync.handoffPending, isTrue);
      expect(a.sync.handoffError, isNotNull);
      gh.down = false;
      a.sync.dispose();
      await a.open(); // 다시 켜면 이어서 표시한다
      await _until(() => !a.sync.handoffPending);
      expect(gh.files, contains(MoveMarker.path));
      expect(gh.archived, isTrue);
    });

    test('no permission to archive: the mark is still left and nothing is retried forever', () async {
      gh.canArchive = false;
      final events = <SyncEvent>[];
      a.sync.events.listen(events.add);
      await moveA();
      expect(gh.files, contains(MoveMarker.path));
      expect(a.sync.handoffPending, isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(events.single.message, contains('archive'));
    });

    test('Google sign-out stops syncing and keeps the notes; signing in again resumes', () async {
      await moveA();
      await a.sync.logoutDrive();
      expect(a.sync.connected, isFalse);
      expect(a.bodies, ['shared note']);
      await a.google();
      await a.sync.connectDrive();
      expect(a.sync.connected, isTrue);
      expect(drive.notes.length, 1);
    });
  });

  group('UI', () {
    late Directory tmp;
    Future<SyncService> make(WidgetTester tester, {Map<String, Object> prefs = const {}, bool drive = true, http.Client? google}) async {
      SharedPreferences.setMockInitialValues(prefs);
      tmp = Directory.systemTemp.createTempSync('n2h-ui');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final notes = NotesController(NoteStore(notesDir: Directory('${tmp.path}/n'), draftsDir: Directory('${tmp.path}/d')));
      final sync = SyncService(
        prefs: await tester.runAsync(SharedPreferences.getInstance).then((v) => v!),
        tokens: MemoryTokenStore(), engine: FakeEngine(), notes: notes,
        drive: !drive ? null : DriveBackend(
          auth: GoogleAuth(clientId: 'c', clientSecret: '', tokens: MemoryTokenStore(), client: google),
          engine: DriveSyncEngine(dir: tmp, stateFile: File('${tmp.path}/s'), api: FakeDrive().api(), appVersion: '0.7.0')),
      );
      addTearDown(sync.dispose);
      return sync;
    }

    Future<void> open(WidgetTester tester, void Function(BuildContext) onTap, {Size size = const Size(1000, 900)}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final settings = (await tester.runAsync(AppSettings.load))!;
      await tester.pumpWidget(AppSettingsScope(settings: settings, child: MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (c) => Scaffold(body: TextButton(onPressed: () => onTap(c), child: const Text('go')))))));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    const linked = {'gh_login': 'octo', 'repo_full_name': 'octo/notes', 'repo_url': 'https://x/y.git'};

    testWidgets('settings: a new user sees only Google sign-in', (tester) async {
      final s = await make(tester);
      await open(tester, (c) => showSettingsDialog(c, s));
      expect(find.text('Google 계정으로 로그인'), findsOneWidget);
      expect(find.text('GitHub로 로그인'), findsNothing);
    });

    testWidgets('settings: an existing GitHub user is offered the move', (tester) async {
      final s = await make(tester, prefs: linked);
      await open(tester, (c) => showSettingsDialog(c, s), size: const Size(360, 1200));
      expect(find.text('Google Drive로 옮기기'), findsOneWidget);
      expect(find.text('octo/notes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('settings: a build without a Google client keeps GitHub', (tester) async {
      final s = await make(tester, drive: false);
      await open(tester, (c) => showSettingsDialog(c, s));
      expect(find.text('Google Drive'), findsNothing);
      expect(find.text('GitHub로 로그인'), findsOneWidget);
    });

    testWidgets('phone: sign-in shows a code to enter, and cancel closes it', (tester) async {
      debugIsMobile = true;
      addTearDown(() => debugIsMobile = null);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final s = await make(tester, google: MockClient((req) async => req.url.path.endsWith('/device/code')
          ? http.Response('{"device_code":"d","user_code":"ABC-DEF-GHI","verification_url":"https://www.google.com/device","interval":5}', 200)
          : http.Response('{"error":"authorization_pending"}', 428)));
      await open(tester, (_) {}, size: const Size(320, 640));
      final context = tester.element(find.text('go'));
      unawaited(showDriveConnectDialog(context, s));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('ABC-DEF-GHI'), findsOneWidget);
      expect(find.text('브라우저 열기'), findsOneWidget);
      expect(copied, 'ABC-DEF-GHI');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('취소'));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('ABC-DEF-GHI'), findsNothing);
      expect(s.driveSignedIn, isFalse);
    });

    testWidgets('migration dialog explains and offers archiving', (tester) async {
      final s = await make(tester, prefs: linked);
      await open(tester, (c) => showDriveMigrationDialog(c, s), size: const Size(340, 700));
      expect(find.text('로그인하고 옮기기'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('나중에'));
      await tester.pumpAndSettle();
      expect(find.text('로그인하고 옮기기'), findsNothing);
    });
  });
}

Future<void> _until(bool Function() ok) async {
  for (var i = 0; i < 200 && !ok(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  expect(ok(), isTrue);
}
