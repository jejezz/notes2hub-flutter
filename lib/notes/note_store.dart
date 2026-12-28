import 'dart:io';

import '../sync/data_format.dart';
import 'note.dart';

/// 디스크 입출력. 메모는 [notesDir]에(나중에 git 저장소 안), 편집 중 초안은
/// 저장소 밖 [draftsDir]에 둔다 — 초안은 동기화 대상이 아니다.
class NoteStore {
  NoteStore({required this.notesDir, required this.draftsDir});

  final Directory notesDir;
  final Directory draftsDir;

  File _noteFile(String id) => File('${notesDir.path}/$id.md');
  File _draftFile(String id) => File('${draftsDir.path}/$id.md');

  Future<List<Note>> loadAll() => _readDir(notesDir);

  /// 저장되지 않은 편집 내용. 파일이 아직 없는 새 메모도 여기에만 있다.
  Future<List<Note>> loadDrafts() => _readDir(draftsDir);

  Future<List<Note>> _readDir(Directory dir) async {
    if (!await dir.exists()) return [];
    final notes = <Note>[];
    await for (final e in dir.list()) {
      if (e is! File || !e.path.endsWith('.md')) continue;
      final name = e.uri.pathSegments.last;
      // 예전 버전 앱을 위한 "Drive로 옮겼음" 안내다 — 이 버전은 이전 화면을 따로 보여준다.
      if (name == '${MoveMarker.noticeId}.md') continue;
      try {
        notes.add(Note.parse(
          await e.readAsString(),
          fallbackId: name.substring(0, name.length - 3),
          fallbackTime: (await e.stat()).modified,
        ));
      } on FileSystemException {
        // 읽을 수 없는 파일은 건너뛴다 — 한 파일 때문에 목록 전체가 막히면 안 된다.
      }
    }
    return notes;
  }

  /// 임시 파일에 쓴 뒤 이름을 바꿔서, 쓰는 도중 꺼져도 기존 파일이 깨지지 않게 한다.
  Future<void> save(Note note) => _inOrder(note.id, () async {
    await _atomicWrite(_noteFile(note.id), note.serialize());
    await _deleteIfExists(_draftFile(note.id));
  });

  Future<void> writeDraft(Note note) =>
      _inOrder(note.id, () => _atomicWrite(_draftFile(note.id), note.serialize()));

  Future<void> clearDraft(String id) => _inOrder(id, () => _deleteIfExists(_draftFile(id)));

  Future<void> delete(String id) => _inOrder(id, () async {
    await _deleteIfExists(_noteFile(id));
    await _deleteIfExists(_draftFile(id));
  });

  /// 메모마다 마지막으로 시작한 파일 작업.
  final _last = <String, Future<void>>{};

  /// 같은 메모의 파일 작업을 부른 순서대로 하나씩 한다. 겹치면 저장한 뒤에 늦게 끝난 초안이 다시 남아,
  /// 다음 실행 때 옛 글이 편집본으로 살아난다.
  Future<void> _inOrder(String id, Future<void> Function() work) {
    final before = _last[id];
    // 앞 작업의 실패는 그것을 부른 쪽이 받는다. 뒤 작업은 그대로 한다.
    final run = before == null ? work() : before.then((_) => work(), onError: (_) => work());
    _last[id] = run;
    void done() {
      if (identical(_last[id], run)) _last.remove(id);
    }

    run.then((_) => done(), onError: (_) => done());
    return run;
  }

  /// 끝나지 않은 파일 작업이 있는가.
  bool get isBusy => _last.isNotEmpty;

  /// 지금까지 시작한 파일 작업이 모두 끝나면 끝난다 (실패해도 던지지 않는다).
  Future<void> idle() async {
    while (_last.isNotEmpty) {
      await Future.wait([for (final f in _last.values) f.then((_) {}, onError: (_) {})]);
    }
  }

  static Future<void> _deleteIfExists(File f) async {
    if (await f.exists()) await f.delete();
  }

  Future<void> _atomicWrite(File target, String content) async {
    await target.parent.create(recursive: true);
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(content, flush: true);
    await tmp.rename(target.path);
  }
}
