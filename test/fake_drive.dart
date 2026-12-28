import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notes2hub/drive/drive_api.dart';

class FakeEntry {
  FakeEntry(this.id, this.name, this.created);
  final String id;
  String name;
  final int created;
  List<String> parents = [];
  Map<String, String> props = {};
  bool folder = false;
  bool trashed = false;
  final revisions = <List<int>>[];
  List<int> get bytes => revisions.last;
  String get text => utf8.decode(bytes);
}

/// 메모리 안의 Google Drive. 앱이 쓰는 REST 호출만 흉내 낸다.
class FakeDrive {
  final entries = <String, FakeEntry>{};
  final calls = <String>[];
  String userId = 'u1';
  String email = 'jane@gmail.com';
  bool offline = false;
  int _n = 0;

  /// 요청을 처리하기 전에 부른다 — 다른 기기가 끼어드는 상황을 만든다.
  void Function(http.Request req)? before;

  late final client = MockClient(_handle);

  DriveApi api() => DriveApi(() async => 'access', client: client, retryDelays: const []);

  FakeEntry add(String name, {String? parent, Map<String, String> props = const {}, bool folder = false, String? text}) {
    final e = FakeEntry('id${++_n}', name, _n)
      ..parents = [?parent]
      ..props = {...props}
      ..folder = folder;
    if (text != null) e.revisions.add(utf8.encode(text));
    return entries[e.id] = e;
  }

  FakeEntry role(String role) => entries.values.firstWhere((e) => e.props['n2hRole'] == role && !_gone(e));
  FakeEntry? note(String id) => entries.values.where((e) => e.name == '$id.md' && !_gone(e)).firstOrNull;
  List<FakeEntry> get notes => [
    for (final e in entries.values)
      if (e.name.endsWith('.md') && !_gone(e)) e,
  ];

  bool _gone(FakeEntry e) => e.trashed || e.parents.any((p) => entries[p] == null || _gone(entries[p]!));

  Map<String, dynamic> _json(FakeEntry e) => {
    'id': e.id,
    'name': e.name,
    'createdTime': '2026-01-01T00:00:00.${'${e.created}'.padLeft(3, '0')}Z',
    'parents': e.parents,
    'trashed': _gone(e),
    'appProperties': e.props,
    if (!e.folder) 'md5Checksum': md5.convert(e.bytes).toString(),
  };

  http.Response _ok(Object j) =>
      http.Response.bytes(utf8.encode(jsonEncode(j)), 200, headers: {'content-type': 'application/json; charset=utf-8'});
  http.Response _missing() => http.Response('{"error":{"message":"File not found","errors":[{"reason":"notFound"}]}}', 404);

  Future<http.Response> _handle(http.Request req) async {
    if (offline) throw http.ClientException('no route');
    before?.call(req);
    final path = req.url.path, q = req.url.queryParameters;
    calls.add('${req.method} $path');
    if (path == '/drive/v3/about') return _ok({'user': {'emailAddress': email, 'permissionId': userId}});

    if (path == '/drive/v3/files' && req.method == 'GET') {
      final query = q['q']!;
      final roles = RegExp(r"key='n2hRole' and value='(\w+)'").allMatches(query).map((m) => m[1]).toSet();
      final parents = RegExp(r"'([^']+)' in parents").allMatches(query).map((m) => m[1]).toSet();
      return _ok({
        'files': [
          for (final e in entries.values)
            if (!_gone(e) && (roles.isEmpty ? e.parents.any(parents.contains) : roles.contains(e.props['n2hRole']))) _json(e),
        ],
      });
    }
    if (path == '/drive/v3/files' && req.method == 'POST') {
      final j = jsonDecode(req.body) as Map<String, dynamic>;
      return _ok(_json(add(
        j['name'] as String,
        parent: (j['parents'] as List?)?.first as String?,
        props: (j['appProperties'] as Map).cast(),
        folder: true,
      )));
    }
    if (path.startsWith('/upload/')) {
      final (meta, bytes) = _multipart(req);
      final FakeEntry e;
      if (req.method == 'POST') {
        e = add(meta['name'] as String, parent: (meta['parents'] as List).first as String);
      } else {
        final hit = entries[path.split('/').last];
        if (hit == null) return _missing();
        e = hit;
      }
      e.props.addAll((meta['appProperties'] as Map).cast());
      e.revisions.add(bytes);
      return _ok(_json(e));
    }
    final parts = path.split('/'); // ['', drive, v3, files, id, revisions?, rev?]
    final e = entries[parts[4]];
    if (e == null) return _missing();
    if (req.method == 'PATCH') {
      e.trashed = (jsonDecode(req.body) as Map)['trashed'] as bool;
      return _ok({'id': e.id});
    }
    if (parts.length == 6) {
      return _ok({
        'revisions': [
          for (var i = 0; i < e.revisions.length; i++) {'id': '$i', 'modifiedTime': '2026-01-0${i + 1}T00:00:00Z'},
        ],
      });
    }
    if (parts.length == 7) return http.Response.bytes(e.revisions[int.parse(parts[6])], 200);
    return q['alt'] == 'media' ? http.Response.bytes(e.bytes, 200) : _ok(_json(e));
  }

  static (Map<String, dynamic>, List<int>) _multipart(http.Request req) {
    final boundary = RegExp('boundary=(.+)').firstMatch(req.headers['Content-Type'] ?? req.headers['content-type']!)![1]!;
    final raw = latin1.decode(req.bodyBytes);
    final parts = raw.split('--$boundary');
    String body(String p) => p.substring(p.indexOf('\r\n\r\n') + 4, p.length - 2);
    return (jsonDecode(utf8.decode(latin1.encode(body(parts[1])))) as Map<String, dynamic>, latin1.encode(body(parts[2])));
  }
}
