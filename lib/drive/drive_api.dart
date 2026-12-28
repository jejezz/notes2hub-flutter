import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'google_auth.dart';

class DriveApiException implements Exception {
  const DriveApiException(this.message, {this.statusCode, this.offline = false});

  final String message;
  final int? statusCode;
  final bool offline;

  bool get notFound => statusCode == 404;

  @override
  String toString() => message;
}

class DriveUser {
  const DriveUser({required this.id, required this.email});

  final String id;
  final String email;
}

class DriveFile {
  const DriveFile({
    required this.id,
    required this.name,
    this.md5,
    this.created = '',
    this.parents = const [],
    this.trashed = false,
    this.props = const {},
  });

  factory DriveFile.fromJson(Map<String, dynamic> j) => DriveFile(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    md5: j['md5Checksum'] as String?,
    created: j['createdTime'] as String? ?? '',
    parents: [for (final p in j['parents'] as List? ?? const []) '$p'],
    trashed: j['trashed'] as bool? ?? false,
    props: {
      for (final e in (j['appProperties'] as Map? ?? const {}).entries) '${e.key}': '${e.value}',
    },
  );

  final String id;
  final String name;

  /// 내용의 MD5 (폴더는 null).
  final String? md5;

  /// 만든 시각(RFC 3339 UTC) — 문자열 순서가 곧 시간 순서다.
  final String created;
  final List<String> parents;
  final bool trashed;

  /// 이 앱만 볼 수 있는 속성.
  final Map<String, String> props;
}

class DriveRevision {
  const DriveRevision({required this.id, required this.time});

  final String id;
  final DateTime time;
}

/// Google Drive REST v3 중 동기화에 필요한 호출만. 한도 초과·서버 오류는 간격을 늘려 다시 시도한다.
class DriveApi {
  DriveApi(
    this.token, {
    this.onUnauthorized,
    http.Client? client,
    this.baseUrl = 'https://www.googleapis.com',
    this.timeout = const Duration(seconds: 60),
    this.retryDelays = const [Duration(seconds: 1), Duration(seconds: 3), Duration(seconds: 8)],
  }) : _client = client ?? http.Client();

  /// 액세스 토큰을 준다. 1시간마다 바뀌므로 요청할 때마다 묻는다.
  final Future<String> Function() token;

  /// 401을 받았을 때 부른다 — 액세스 토큰을 버리게 한 뒤 한 번 다시 시도한다.
  final void Function()? onUnauthorized;
  final String baseUrl;
  final Duration timeout;
  final List<Duration> retryDelays;
  final http.Client _client;

  static const folderType = 'application/vnd.google-apps.folder';
  static const _fields = 'id,name,md5Checksum,createdTime,parents,trashed,appProperties';

  Uri _uri(String path, [Map<String, String> query = const {}]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query.isEmpty ? null : query);

  Future<http.Response> _send(String method, Uri uri, {List<int>? body, String? contentType}) async {
    var renewed = false;
    for (var attempt = 0; ; attempt++) {
      http.Response? res;
      Object? failure;
      try {
        final req = http.Request(method, uri)..headers['Authorization'] = 'Bearer ${await token()}';
        if (contentType != null) req.headers['Content-Type'] = contentType;
        if (body != null) req.bodyBytes = body;
        res = await _client.send(req).then(http.Response.fromStream).timeout(timeout);
      } on GoogleAuthException {
        rethrow;
      } on Exception catch (e) {
        failure = e;
      }
      if (res?.statusCode == 401 && !renewed) {
        renewed = true;
        onUnauthorized?.call();
        continue;
      }
      if (res != null && res.statusCode >= 200 && res.statusCode < 300) return res;
      final reason = res == null ? '' : _reason(res);
      final retry =
          res == null ||
          res.statusCode == 429 ||
          res.statusCode >= 500 ||
          (res.statusCode == 403 && reason.toLowerCase().contains('ratelimit'));
      if (retry && attempt < retryDelays.length) {
        await Future<void>.delayed(retryDelays[attempt]);
        continue;
      }
      if (res == null) throw DriveApiException('Network error: $failure', offline: true);
      throw DriveApiException(
        'Google Drive ${res.statusCode}: $reason',
        statusCode: res.statusCode,
        offline: res.statusCode >= 500 || res.statusCode == 429,
      );
    }
  }

  static String _reason(http.Response res) {
    try {
      final e = (jsonDecode(res.body) as Map)['error'] as Map;
      final errors = e['errors'];
      final reason = errors is List && errors.isNotEmpty ? (errors.first as Map)['reason'] : null;
      return [?reason, ?e['message']].join(' — ');
    } catch (_) {
      return res.reasonPhrase ?? '';
    }
  }

  static Map<String, dynamic> _json(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;

  Future<DriveUser> user() async {
    final j = _json(await _send('GET', _uri('/drive/v3/about', {'fields': 'user(emailAddress,permissionId)'})));
    final u = j['user'] as Map<String, dynamic>;
    return DriveUser(id: u['permissionId'] as String, email: u['emailAddress'] as String? ?? '');
  }

  Future<List<DriveFile>> list(String query) async {
    final out = <DriveFile>[];
    String? page;
    do {
      final j = _json(await _send('GET', _uri('/drive/v3/files', {
        'q': query,
        'pageSize': '1000',
        'spaces': 'drive',
        'fields': 'nextPageToken,incompleteSearch,files($_fields)',
        'pageToken': ?page,
      })));
      // 일부만 온 목록을 믿으면 "없는 파일 = 지워진 파일"로 오해한다.
      if (j['incompleteSearch'] == true) throw const DriveApiException('Google Drive returned an incomplete list', offline: true);
      out.addAll([for (final f in j['files'] as List? ?? const []) DriveFile.fromJson(f as Map<String, dynamic>)]);
      page = j['nextPageToken'] as String?;
    } while (page != null);
    return out;
  }

  /// 없으면 null.
  Future<DriveFile?> get(String id) async {
    try {
      return DriveFile.fromJson(_json(await _send('GET', _uri('/drive/v3/files/$id', {'fields': _fields}))));
    } on DriveApiException catch (e) {
      if (e.notFound) return null;
      rethrow;
    }
  }

  Future<Uint8List> download(String id) async => (await _send('GET', _uri('/drive/v3/files/$id', {'alt': 'media'}))).bodyBytes;

  Future<DriveFile> createFolder(String name, {String? parent, Map<String, String> props = const {}}) async {
    final r = await _send(
      'POST',
      _uri('/drive/v3/files', {'fields': _fields}),
      contentType: 'application/json; charset=utf-8',
      body: utf8.encode(jsonEncode({
        'name': name,
        'mimeType': folderType,
        'appProperties': props,
        if (parent != null) 'parents': [parent],
      })),
    );
    return DriveFile.fromJson(_json(r));
  }

  /// [id]가 null이면 [parent] 안에 새로 만들고, 있으면 내용을 바꾼다.
  /// [keepRevision]은 이 버전을 Drive가 자동으로 정리(30일)하지 않게 한다.
  Future<DriveFile> upload({
    String? id,
    String? parent,
    required String name,
    required String mimeType,
    required List<int> bytes,
    Map<String, String> props = const {},
    bool keepRevision = false,
  }) async {
    const boundary = 'notes2hub-5b1f0c7e9d3a4e62';
    final body = BytesBuilder(copy: false)
      ..add(utf8.encode('--$boundary\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode({
            'name': name,
            'appProperties': props,
            if (id == null && parent != null) 'parents': [parent],
          })}\r\n--$boundary\r\nContent-Type: $mimeType\r\n\r\n'))
      ..add(bytes)
      ..add(ascii.encode('\r\n--$boundary--\r\n'));
    final payload = body.takeBytes();
    Future<http.Response> send(bool keep) => _send(
      id == null ? 'POST' : 'PATCH',
      _uri('/upload/drive/v3/files${id == null ? '' : '/$id'}', {
        'uploadType': 'multipart',
        'fields': _fields,
        if (keep) 'keepRevisionForever': 'true',
      }),
      contentType: 'multipart/related; boundary=$boundary',
      body: payload,
    );
    try {
      return DriveFile.fromJson(_json(await send(keepRevision)));
    } on DriveApiException catch (e) {
      // 영구 보관 버전은 파일당 200개까지다. 한도에 걸려도 저장 자체는 되어야 한다.
      final rejected = e.statusCode == 400 || e.statusCode == 403;
      if (!keepRevision || !rejected) rethrow;
      return DriveFile.fromJson(_json(await send(false)));
    }
  }

  /// 휴지통으로 옮긴다 (Drive에서 30일 동안 되살릴 수 있다).
  Future<void> trash(String id) => _send(
    'PATCH',
    _uri('/drive/v3/files/$id', {'fields': 'id'}),
    contentType: 'application/json',
    body: utf8.encode('{"trashed":true}'),
  );

  /// 최근 순.
  Future<List<DriveRevision>> revisions(String id) async {
    final out = <DriveRevision>[];
    String? page;
    do {
      final j = _json(await _send('GET', _uri('/drive/v3/files/$id/revisions', {
        'pageSize': '1000',
        'fields': 'nextPageToken,revisions(id,modifiedTime)',
        'pageToken': ?page,
      })));
      for (final r in j['revisions'] as List? ?? const []) {
        final m = r as Map<String, dynamic>;
        out.add(DriveRevision(id: m['id'] as String, time: DateTime.parse(m['modifiedTime'] as String).toLocal()));
      }
      page = j['nextPageToken'] as String?;
    } while (page != null);
    return out.reversed.toList();
  }

  Future<Uint8List> downloadRevision(String id, String revision) async =>
      (await _send('GET', _uri('/drive/v3/files/$id/revisions/$revision', {'alt': 'media'}))).bodyBytes;
}
