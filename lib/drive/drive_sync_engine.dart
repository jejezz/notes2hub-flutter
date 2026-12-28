import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:uuid/uuid.dart';

import '../notes/note.dart';
import '../sync/data_format.dart';
import '../sync/sync_models.dart';
import 'drive_api.dart';
import 'google_auth.dart';

/// Drive의 데이터가 이 앱보다 새 형식이다.
class UpdateRequiredException implements Exception {
  const UpdateRequiredException(this.version);

  /// 그 데이터를 쓴 앱 버전.
  final String version;

  @override
  String toString() => 'This data was written by Notes2Hub $version. Please update the app.';
}

/// Google Drive로 동기화하는 [SyncEngine].
///
/// Drive에는 `Notes2Hub/notes/*.md`, `Notes2Hub/assets/*`, `Notes2Hub/notes2hub.json`(형식·앱 버전)을 둔다.
/// 폴더와 표시 파일은 이름이 아니라 appProperties(`n2hRole`)로 찾는다 — 사용자가 이름을 바꿔도 된다.
///
/// 병합은 파일 단위 3-way다: 로컬(L)·원격(R)의 MD5를 마지막으로 맞춘 값(B, [stateFile])과 비교한다.
/// 양쪽이 같은 메모를 고쳤으면 원격이 본 파일, 로컬은 충돌 사본 (docs/PLAN.md §5와 같은 규칙).
class DriveSyncEngine implements SyncEngine {
  DriveSyncEngine({required this.dir, required this.stateFile, required this.api, required this.appVersion});

  /// 안에 `notes/`와 `assets/`가 있는 폴더.
  final Directory dir;
  final File stateFile;
  final DriveApi api;
  final String appVersion;

  /// 주고받는 중이면 (끝낸 파일 수, 전체). 처음 옮길 때는 몇 분 걸릴 수 있어 화면에 보여준다.
  final progress = ValueNotifier<(int, int)?>(null);

  static const rootName = 'Notes2Hub';
  static const manifestName = 'notes2hub.json';
  static const _role = 'n2hRole';
  static const _uuid = Uuid();

  /// 첨부는 이름이 uuid라 내용이 바뀌지 않는다 — 크기·시각이 같으면 다시 해시하지 않는다.
  Map<String, (int, int, String)> _assetCache = {};

  // ---- SyncEngine ------------------------------------------------------------

  /// 로그인한 계정의 Drive에 폴더를 준비한다. 지난번과 다른 계정이면 기준 상태를 버린다.
  @override
  Future<SyncResult> connect({String remoteUrl = '', String token = ''}) => _guard(() async {
    final user = await api.user();
    var st = await _load();
    if (st.account != user.id) st = _State(account: user.id);
    try {
      await _layout(st);
    } finally {
      await _save(st);
    }
    return const SyncResult();
  });

  @override
  Future<SyncStatus> status() async {
    final st = await _load();
    final local = await _scan();
    final ids = <String>{};
    var changed = 0;
    for (final rel in {...local.keys, ...st.files.keys}) {
      if (local[rel] == st.files[rel]?.md5) continue;
      changed++;
      if (rel.startsWith('notes/')) ids.add(rel.substring(6, rel.length - 3));
    }
    return SyncStatus(changed: changed, pendingNotes: ids);
  }

  @override
  Future<SyncResult> sync({String token = '', GitIdentity? identity, required String deviceLabel}) =>
      _guard(() => _run(label: deviceLabel, pullOnly: false));

  @override
  Future<SyncResult> pull({String token = ''}) => _guard(() => _run(label: '', pullOnly: true));

  @override
  Future<List<NoteVersion>> history(String noteId, {int limit = 100}) async {
    final id = (await _load()).files['notes/$noteId.md']?.id;
    if (id == null) return const [];
    final revisions = await api.revisions(id);
    return [
      for (final r in revisions.take(limit)) NoteVersion(sha: r.id, time: r.time, message: 'Google Drive'),
    ];
  }

  @override
  Future<String?> versionContent(String sha, String noteId) async {
    final id = (await _load()).files['notes/$noteId.md']?.id;
    if (id == null) return null;
    try {
      return utf8.decode(await api.downloadRevision(id, sha), allowMalformed: true);
    } on DriveApiException catch (e) {
      if (e.notFound) return null;
      rethrow;
    }
  }

  // ---- 이전(migration) -------------------------------------------------------

  /// 연결된 Drive 폴더 id ([connect] 뒤에만 있다).
  Future<String?> rootId() async => (await _load()).root;

  /// 이 계정으로 [id] 폴더를 볼 수 있는가 — 다른 계정으로 로그인했는지 가려낸다.
  Future<bool> canSeeFolder(String id) async {
    final f = await api.get(id);
    return f != null && !f.trashed;
  }

  /// 옮겨 온 시점의 내용([md5s], 경로 → MD5)을 기준으로 삼는다. 이미 맞춘 파일은 건드리지 않는다.
  Future<void> seedBase(Map<String, String> md5s) async {
    final st = await _load();
    for (final e in md5s.entries) {
      st.files.putIfAbsent(e.key, () => _Base(null, e.value));
    }
    await _save(st);
  }

  /// 메모는 줄바꿈을 LF로 맞춰 비교한다. Windows의 git은 설정에 따라 CRLF로 내려받는데, 그대로 비교하면
  /// 고치지 않은 메모가 모두 "바뀐 것"이 된다.
  static Uint8List canonical(String rel, Uint8List bytes) {
    if (!rel.endsWith('.md') || !bytes.contains(13)) return bytes;
    final out = BytesBuilder(copy: false);
    var from = 0;
    for (var i = 0; i + 1 < bytes.length; i++) {
      if (bytes[i] == 13 && bytes[i + 1] == 10) {
        out.add(Uint8List.sublistView(bytes, from, i));
        from = i + 1;
      }
    }
    out.add(Uint8List.sublistView(bytes, from));
    return out.takeBytes();
  }

  static String hash(String rel, Uint8List bytes) => md5.convert(canonical(rel, bytes)).toString();

  /// 동기화 대상인가. 앱이 남기는 이전 안내 메모와 임시 파일은 뺀다.
  static bool isTracked(String rel) {
    final slash = rel.indexOf('/');
    if (slash < 0) return false;
    final folder = rel.substring(0, slash), name = rel.substring(slash + 1);
    // Drive의 파일 이름은 무엇이든 될 수 있다 — 폴더 밖을 가리키거나 저장할 수 없는 이름은 받지 않는다.
    if (name.isEmpty || name.startsWith('.') || RegExp(r'[\\/:*?"<>|\x00-\x1f]').hasMatch(name)) return false;
    if (folder == 'notes') return name.endsWith('.md') && rel != MoveMarker.noticePath;
    return folder == 'assets' && !name.endsWith('.tmp');
  }

  // ---- 원격 폴더 --------------------------------------------------------------

  /// 루트·notes·assets 폴더를 찾고 없으면 만든다. 형식이 더 새것이면 [UpdateRequiredException].
  /// [create]가 false인데 없는 것이 있으면 false를 돌려준다.
  Future<bool> _layout(_State st, {bool create = true}) async {
    Future<List<DriveFile>> find() => api.list(
      'trashed = false and (${['root', 'notes', 'assets', 'manifest'].map((r) => "appProperties has { key='$_role' and value='$r' }").join(' or ')})',
    );
    var found = await find();

    DriveFile? pick(String role, String? parent) {
      final c = [
        for (final f in found)
          if (f.props[_role] == role && (parent == null || f.parents.contains(parent))) f,
      ]..sort(_oldestFirst);
      return c.firstOrNull;
    }

    /// 있으면 그것을, 없으면 만든다. 두 기기가 동시에 만들면 먼저 만든 쪽을 함께 쓴다.
    Future<DriveFile?> ensure(String role, String name, String? parent, String? known) async {
      final hit = pick(role, parent);
      if (hit != null) return hit;
      if (known != null) {
        final old = await api.get(known);
        if (old != null && !old.trashed) {
          // 있는데 목록에 안 나왔다: 없다고 믿고 새로 만들면 데이터가 갈라진다.
          throw const DriveApiException('Google Drive listing is not up to date yet', offline: true);
        }
      }
      if (!create) return null;
      final mine = await api.createFolder(name, parent: parent, props: {_role: role});
      found = await find();
      final first = pick(role, parent) ?? mine;
      if (first.id != mine.id && _oldestFirst(first, mine) < 0) {
        await api.trash(mine.id);
        return first;
      }
      return mine;
    }

    final root = await ensure('root', rootName, null, st.root);
    if (root == null) return false;

    final manifest = pick('manifest', root.id);
    final format = int.tryParse(manifest?.props['format'] ?? '') ?? 0;
    final writer = manifest?.props['app'] ?? '';
    if (format > kDataFormat) throw UpdateRequiredException(writer);

    // 폴더가 바뀌었으면(지워서 새로 만들었거나 다른 폴더로 합쳐짐) 옛 기준은 무효다.
    // 기준을 남겨 두면 "원격에 없음 = 지워짐"으로 보고 로컬 메모를 지우게 된다.
    if (st.root != root.id) {
      st
        ..files.clear()
        ..notes = null
        ..assets = null
        ..root = root.id;
    }
    final notes = await ensure('notes', 'notes', root.id, st.notes);
    final assets = await ensure('assets', 'assets', root.id, st.assets);
    if (notes == null || assets == null) return false;
    if (st.notes != notes.id) st.files.removeWhere((k, _) => k.startsWith('notes/'));
    if (st.assets != assets.id) st.files.removeWhere((k, _) => k.startsWith('assets/'));
    st
      ..notes = notes.id
      ..assets = assets.id;

    // 데이터를 쓰기 전에 형식을 먼저 알린다. 버전은 올라가기만 한다.
    if (create && (manifest == null || format < kDataFormat || compareVersions(writer, appVersion) < 0)) {
      final app = compareVersions(writer, appVersion) < 0 ? appVersion : writer;
      await api.upload(
        id: manifest?.id,
        parent: root.id,
        name: manifestName,
        mimeType: 'application/json',
        props: {_role: 'manifest', 'format': '$kDataFormat', 'app': app},
        bytes: utf8.encode('${const JsonEncoder.withIndent('  ').convert({
          'app': rootName,
          'format': kDataFormat,
          'appVersion': app,
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        })}\n'),
      );
    }
    return true;
  }

  static int _oldestFirst(DriveFile a, DriveFile b) {
    final c = a.created.compareTo(b.created);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  // ---- 동기화 -----------------------------------------------------------------

  Future<SyncResult> _run({required String label, required bool pullOnly}) async {
    final st = await _load();
    final t = _Tally();
    try {
      if (!await _layout(st, create: !pullOnly)) return const SyncResult(needsSync: true);
      // 도중에 어느 한쪽이 바뀐 파일은 건너뛰고 다시 훑는다.
      for (var pass = 0; pass < 3; pass++) {
        t.again = false;
        await _pass(st, t, label: label, pullOnly: pullOnly);
        if (!t.again || pullOnly) break;
      }
    } catch (e) {
      final r = _failure(e);
      return SyncResult(
        committed: t.uploaded,
        integrated: t.integrated,
        conflictCopies: t.copies,
        error: r.error,
        authFailed: r.authFailed,
        offline: r.offline,
        updateRequired: r.updateRequired,
      );
    } finally {
      progress.value = null;
      await _save(st);
    }
    return SyncResult(
      committed: t.uploaded,
      pushed: !pullOnly,
      integrated: t.integrated,
      conflictCopies: t.copies,
      needsSync: t.needsSync,
    );
  }

  Future<void> _pass(_State st, _Tally t, {required String label, required bool pullOnly}) async {
    final groups = <String, List<DriveFile>>{};
    final relOf = {for (final e in st.files.entries) ?e.value.id: e.key};
    for (final f in await api.list("('${st.notes}' in parents or '${st.assets}' in parents) and trashed = false")) {
      final folder = f.parents.contains(st.notes) ? 'notes' : 'assets';
      // 이미 아는 파일은 Drive에서 이름을 바꿨어도 같은 메모다.
      final rel = relOf[f.id] ?? '$folder/${f.name}';
      if (f.md5 != null && isTracked(rel)) (groups[rel] ??= []).add(f);
    }
    final remote = <String, DriveFile>{};
    for (final MapEntry(key: rel, value: files) in groups.entries) {
      files.sort(_oldestFirst);
      remote[rel] = files.first;
      // 두 기기가 같은 파일을 동시에 처음 올리면 같은 이름이 둘 생긴다 (Drive는 이름이 고유하지 않다).
      if (!pullOnly) {
        for (final extra in files.skip(1)) {
          await _foldDuplicate(rel, files.first, extra, t, label);
        }
      }
    }

    final local = await _scan();
    final jobs = <Future<void> Function()>[];
    for (final rel in {...local.keys, ...remote.keys, ...st.files.keys}) {
      final l = local[rel], r = remote[rel], b = st.files[rel];
      if (l == r?.md5) {
        if (r == null) {
          st.files.remove(rel);
        } else {
          st.files[rel] = _Base(r.id, r.md5!);
        }
      } else if (l == b?.md5) {
        jobs.add(r == null ? () => _deleteLocal(st, t, rel, l!, b!) : () => _download(st, t, rel, l, r));
      } else if (pullOnly) {
        if (r?.md5 != b?.md5) t.needsSync = true;
      } else if (r?.md5 == b?.md5) {
        jobs.add(l == null ? () => _trashRemote(st, t, rel, r!) : () => _upload(st, t, rel, l, r));
      } else if (l == null) {
        jobs.add(() => _download(st, t, rel, null, r!)); // 로컬이 지웠지만 원격이 고쳤다: 살린다.
      } else if (r == null) {
        jobs.add(() => _upload(st, t, rel, l, null)); // 원격이 지웠지만 로컬이 고쳤다: 살린다.
      } else {
        jobs.add(() => _download(st, t, rel, l, r, keepCopyAs: rel.startsWith('notes/') ? label : null));
      }
    }
    await _pool(jobs, st);
  }

  /// 몇 개씩 동시에 실행한다. 중간에 끊겨도 이어서 할 수 있게 기준 상태를 틈틈이 저장한다.
  Future<void> _pool(List<Future<void> Function()> jobs, _State st) async {
    const width = 4, chunk = 24;
    var done = 0;
    if (jobs.isNotEmpty) progress.value = (0, jobs.length);
    for (var i = 0; i < jobs.length; i += chunk) {
      final queue = jobs.sublist(i, min(i + chunk, jobs.length)).iterator;
      Object? failure;
      StackTrace? trace;
      Future<void> worker() async {
        while (failure == null && queue.moveNext()) {
          try {
            final job = queue.current;
            await job();
            progress.value = (++done, jobs.length);
          } catch (e, s) {
            failure ??= e;
            trace ??= s;
          }
        }
      }

      await Future.wait([for (var w = 0; w < width; w++) worker()]);
      await _save(st);
      if (failure != null) Error.throwWithStackTrace(failure!, trace!);
    }
  }

  Future<void> _upload(_State st, _Tally t, String rel, String l, DriveFile? r) async {
    final file = File('${dir.path}/$rel');
    if (!await file.exists()) {
      t.again = true;
      return;
    }
    final bytes = canonical(rel, await file.readAsBytes());
    if (md5.convert(bytes).toString() != l) {
      t.again = true; // 훑은 뒤에 또 저장했다.
      return;
    }
    if (r != null) {
      // Drive v3에는 조건부 쓰기가 없다. 올리기 직전에 다시 확인해 다른 기기의 변경을 덮는 틈을 줄인다.
      final now = await api.get(r.id);
      if (now == null || now.trashed || now.md5 != r.md5) {
        t.again = true;
        return;
      }
    }
    final isNote = rel.startsWith('notes/');
    final up = await api.upload(
      id: r?.id,
      parent: isNote ? st.notes : st.assets,
      name: r?.name ?? rel.substring(rel.indexOf('/') + 1),
      mimeType: isNote ? 'text/markdown' : _mime(rel),
      bytes: bytes,
      props: {'app': appVersion},
      keepRevision: isNote,
    );
    if (up.md5 != l) throw DriveApiException('Upload of $rel was corrupted');
    st.files[rel] = _Base(up.id, l);
    t.uploaded++;
  }

  /// [r]을 받아 로컬에 쓴다. [keepCopyAs]가 있으면 밀려나는 로컬 메모를 충돌 사본으로 남긴다.
  Future<void> _download(_State st, _Tally t, String rel, String? l, DriveFile r, {String? keepCopyAs}) async {
    final bytes = await api.download(r.id);
    if (md5.convert(bytes).toString() != r.md5) {
      t.again = true; // 목록을 본 뒤에 다른 기기가 또 올렸다.
      return;
    }
    if (await _localHash(rel) != l) {
      t.again = true; // 그 사이 이 기기에서 저장했다 — 덮어쓰지 않는다.
      return;
    }
    if (keepCopyAs != null) {
      await _writeCopy(rel, utf8.decode(await File('${dir.path}/$rel').readAsBytes(), allowMalformed: true), keepCopyAs);
      t
        ..copies += 1
        ..again = true;
    }
    await _write(rel, bytes);
    st.files[rel] = _Base(r.id, r.md5!);
    t.integrated = true;
  }

  Future<void> _deleteLocal(_State st, _Tally t, String rel, String l, _Base b) async {
    // 목록에 없다고 바로 지우지 않는다: 정말 지워졌는지 파일을 직접 확인한다.
    if (b.id != null) {
      final f = await api.get(b.id!);
      if (f != null && !f.trashed) return;
    }
    if (await _localHash(rel) != l) {
      t.again = true;
      return;
    }
    await File('${dir.path}/$rel').delete();
    st.files.remove(rel);
    t.integrated = true;
  }

  Future<void> _trashRemote(_State st, _Tally t, String rel, DriveFile r) async {
    final now = await api.get(r.id);
    if (now != null && !now.trashed) {
      if (now.md5 != r.md5) {
        t.again = true;
        return;
      }
      await api.trash(r.id);
    }
    st.files.remove(rel);
    t.uploaded++;
  }

  Future<void> _foldDuplicate(String rel, DriveFile keep, DriveFile extra, _Tally t, String label) async {
    if (extra.md5 != keep.md5) {
      if (!rel.startsWith('notes/')) return;
      await _writeCopy(rel, utf8.decode(await api.download(extra.id), allowMalformed: true), label);
      t
        ..copies += 1
        ..integrated = true;
    }
    await api.trash(extra.id);
  }

  Future<void> _writeCopy(String rel, String text, String label) async {
    final now = DateTime.now();
    final stamp = '${now.year}-${'${now.month}'.padLeft(2, '0')}-${'${now.day}'.padLeft(2, '0')}';
    final copy = conflictCopyOf(
      Note.parse(text, fallbackId: rel.substring(6, rel.length - 3), fallbackTime: now),
      newId: _uuid.v4(),
      label: '$label $stamp',
      now: now,
    );
    await _write('notes/${copy.id}.md', utf8.encode(copy.serialize()));
  }

  // ---- 로컬 파일 ---------------------------------------------------------------

  Future<void> _write(String rel, List<int> bytes) async {
    final target = File('${dir.path}/$rel');
    await target.parent.create(recursive: true);
    // NoteStore가 쓰는 `.tmp`와 겹치지 않게 다른 이름을 쓴다.
    final tmp = File('${target.path}.sync.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(target.path);
  }

  Future<String?> _localHash(String rel) async {
    final f = File('${dir.path}/$rel');
    return await f.exists() ? hash(rel, await f.readAsBytes()) : null;
  }

  Future<Map<String, String>> _scan() async {
    final path = dir.path, cache = _assetCache;
    final (files, next) = await Isolate.run(() => _scanFiles(path, cache));
    _assetCache = next;
    return files;
  }

  static (Map<String, String>, Map<String, (int, int, String)>) _scanFiles(
    String path,
    Map<String, (int, int, String)> cache,
  ) {
    final out = <String, String>{};
    final next = <String, (int, int, String)>{};
    for (final folder in ['notes', 'assets']) {
      final d = Directory('$path/$folder');
      if (!d.existsSync()) continue;
      for (final f in d.listSync().whereType<File>()) {
        final rel = '$folder/${f.uri.pathSegments.last}';
        if (!isTracked(rel)) continue;
        try {
          if (folder == 'notes') {
            out[rel] = hash(rel, f.readAsBytesSync());
            continue;
          }
          final s = f.statSync();
          final size = s.size, time = s.modified.microsecondsSinceEpoch;
          final old = cache[rel];
          final h = old != null && old.$1 == size && old.$2 == time ? old.$3 : hash(rel, f.readAsBytesSync());
          out[rel] = h;
          next[rel] = (size, time, h);
        } on PathNotFoundException {
          // 훑는 사이 지워졌다.
        }
      }
    }
    return (out, next);
  }

  static String _mime(String rel) => switch (rel.split('.').last.toLowerCase()) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'bmp' => 'image/bmp',
    'heic' => 'image/heic',
    _ => 'application/octet-stream',
  };

  // ---- 기준 상태 ---------------------------------------------------------------

  /// 파일이 없거나 깨졌으면 빈 상태 — 기준이 없으면 아무것도 지우지 않고 양쪽을 합치므로 안전하다.
  Future<_State> _load() async {
    try {
      return _State.fromJson(jsonDecode(await stateFile.readAsString()) as Map<String, dynamic>);
    } catch (_) {
      return _State();
    }
  }

  Future<void> _save(_State st) async {
    await stateFile.parent.create(recursive: true);
    final tmp = File('${stateFile.path}.tmp');
    await tmp.writeAsString(jsonEncode(st.toJson()), flush: true);
    await tmp.rename(stateFile.path);
  }

  Future<SyncResult> _guard(Future<SyncResult> Function() body) async {
    try {
      return await body();
    } catch (e) {
      return _failure(e);
    }
  }

  static SyncResult _failure(Object e) => switch (e) {
    UpdateRequiredException() => SyncResult(error: '$e', updateRequired: e.version),
    GoogleAuthException() => SyncResult(error: '$e', authFailed: e.revoked, offline: e.offline),
    DriveApiException() => SyncResult(error: '$e', authFailed: e.statusCode == 401, offline: e.offline),
    _ => SyncResult(error: '$e'),
  };
}

class _Tally {
  int uploaded = 0;
  int copies = 0;
  bool integrated = false;
  bool needsSync = false;
  bool again = false;
}

class _Base {
  const _Base(this.id, this.md5);

  /// Drive 파일 id. GitHub에서 옮겨 온 기준([DriveSyncEngine.seedBase])이면 아직 모른다.
  final String? id;
  final String md5;
}

class _State {
  _State({this.account, this.root, this.notes, this.assets, Map<String, _Base>? files}) : files = files ?? {};

  factory _State.fromJson(Map<String, dynamic> j) => _State(
    account: j['account'] as String?,
    root: j['root'] as String?,
    notes: j['notes'] as String?,
    assets: j['assets'] as String?,
    files: {
      for (final e in (j['files'] as Map<String, dynamic>).entries)
        e.key: _Base((e.value as List)[0] as String?, (e.value as List)[1] as String),
    },
  );

  String? account, root, notes, assets;
  final Map<String, _Base> files;

  Map<String, dynamic> toJson() => {
    'account': account,
    'root': root,
    'notes': notes,
    'assets': assets,
    'files': {for (final e in files.entries) e.key: [e.value.id, e.value.md5]},
  };
}
