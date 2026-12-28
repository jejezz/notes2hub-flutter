import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../auth/token_store.dart';

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.message, {this.revoked = false, this.offline = false});

  final String message;

  /// Google이 갱신 토큰을 거절했다 — 다시 로그인해야 한다.
  final bool revoked;
  final bool offline;

  @override
  String toString() => message;
}

/// Google 로그인: 기본 브라우저에서 승인하고 `http://127.0.0.1:<port>`로 돌려받는다(PKCE).
/// 코드를 옮겨 적을 필요가 없다. 갱신 토큰만 OS 보안 저장소에 두고, 1시간짜리 액세스 토큰은 메모리에만 둔다.
///
/// 권한은 `drive.file` 하나 — 이 앱이 만든 파일만 보고, 사용자의 다른 Drive 파일은 볼 수 없다.
class GoogleAuth {
  GoogleAuth({
    required this.clientId,
    required this.clientSecret,
    required this.tokens,
    http.Client? client,
    this.authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth',
    this.tokenEndpoint = 'https://oauth2.googleapis.com/token',
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  static const scope = 'https://www.googleapis.com/auth/drive.file';

  final String clientId;
  final String clientSecret;
  final TokenStore tokens;
  final String authEndpoint;
  final String tokenEndpoint;
  final Duration timeout;
  final http.Client _client;

  String? _refresh;
  String? _access;
  DateTime _expires = DateTime.fromMillisecondsSinceEpoch(0);
  Future<String>? _refreshing;

  bool get signedIn => _refresh != null;

  /// 저장된 로그인을 읽는다. 보안 저장소를 읽지 못하면 던진다(로그아웃과 구별한다).
  Future<void> load() async => _refresh = await tokens.read();

  /// 브라우저를 열어 승인을 받는다. [openBrowser]가 URL을 연다. [cancelled]가 끝나면 그만두고 false.
  Future<bool> signIn({
    required Future<void> Function(Uri url) openBrowser,
    required String donePage,
    Future<void>? cancelled,
    Duration wait = const Duration(minutes: 5),
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      final redirect = 'http://127.0.0.1:${server.port}';
      final verifier = _random(64), state = _random(24);
      final challenge = base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');
      final reply = _awaitRedirect(server, state, donePage);
      await openBrowser(Uri.parse(authEndpoint).replace(queryParameters: {
        'client_id': clientId,
        'redirect_uri': redirect,
        'response_type': 'code',
        'scope': scope,
        'state': state,
        'code_challenge': challenge,
        'code_challenge_method': 'S256',
        // 이미 승인한 계정도 이 기기용 갱신 토큰을 받아야 한다.
        'access_type': 'offline',
        'prompt': 'consent select_account',
      }));
      final params = await Future.any<Map<String, String>?>([
        reply,
        if (cancelled != null) cancelled.then((_) => null),
        Future.delayed(wait, () => null),
      ]);
      if (params == null) return false;
      if (params['error'] != null) throw GoogleAuthException('Google: ${params['error']}');
      final j = await _token({
        'grant_type': 'authorization_code',
        'code': params['code'] ?? '',
        'redirect_uri': redirect,
        'code_verifier': verifier,
      });
      if (!'${j['scope'] ?? scope}'.split(' ').contains(scope)) {
        throw const GoogleAuthException('Google Drive permission was not granted');
      }
      final refresh = j['refresh_token'];
      if (refresh is! String || refresh.isEmpty) throw const GoogleAuthException('Google returned no refresh token');
      await tokens.write(refresh);
      _refresh = refresh;
      _accept(j);
      return true;
    } finally {
      await server.close(force: true);
    }
  }

  /// 승인 결과가 담긴 요청 하나를 기다린다. 브라우저가 함께 보내는 favicon 요청이나, state가 맞지 않는
  /// (다른 프로그램이 보낸) 요청은 무시한다.
  Future<Map<String, String>?> _awaitRedirect(HttpServer server, String state, String donePage) async {
    await for (final req in server) {
      final q = req.uri.queryParameters;
      final match = q['state'] == state && (q['code'] != null || q['error'] != null);
      try {
        if (match) {
          req.response
            ..headers.contentType = ContentType.html
            ..write('<!doctype html><meta charset="utf-8"><title>Notes2Hub</title>'
                '<body style="font:16px system-ui;padding:3em;text-align:center">${htmlEscape.convert(donePage)}</body>');
        } else {
          req.response.statusCode = HttpStatus.notFound;
        }
        await req.response.close();
      } catch (_) {
        // 브라우저가 먼저 끊어도 코드는 이미 받았다.
      }
      if (match) return q;
    }
    return null;
  }

  /// 쓸 수 있는 액세스 토큰. 만료가 가까우면 갱신한다. 동시에 불러도 갱신은 한 번만 한다.
  Future<String> accessToken() async {
    final a = _access;
    if (a != null && DateTime.now().isBefore(_expires)) return a;
    return _refreshing ??= _renew().whenComplete(() => _refreshing = null);
  }

  /// 서버가 401을 준 액세스 토큰을 버린다 — 다음 호출에서 새로 받는다.
  void invalidateAccess() => _access = null;

  Future<String> _renew() async {
    final r = _refresh;
    if (r == null) throw const GoogleAuthException('Not signed in', revoked: true);
    final j = await _token({'grant_type': 'refresh_token', 'refresh_token': r});
    _accept(j);
    return _access!;
  }

  void _accept(Map<String, dynamic> j) {
    _access = j['access_token'] as String;
    final secs = (j['expires_in'] as num?)?.toInt() ?? 3600;
    // 동기화 도중에 만료되지 않게 여유를 둔다.
    _expires = DateTime.now().add(Duration(seconds: max(0, secs - 300)));
  }

  Future<Map<String, dynamic>> _token(Map<String, String> body) async {
    final http.Response res;
    try {
      res = await _client.post(Uri.parse(tokenEndpoint), body: {
        'client_id': clientId,
        if (clientSecret.isNotEmpty) 'client_secret': clientSecret,
        ...body,
      }).timeout(timeout);
    } on Exception catch (e) {
      throw GoogleAuthException('Network error: ${e.runtimeType}', offline: true);
    }
    Object? j;
    try {
      j = jsonDecode(res.body);
    } catch (_) {}
    if (res.statusCode == 200 && j is Map<String, dynamic> && j['access_token'] is String) return j;
    // 응답 본문을 통째로 남기지 않는다 — 오류 코드와 설명만.
    final code = j is Map ? j['error'] : null, desc = j is Map ? j['error_description'] : null;
    throw GoogleAuthException(
      'Google sign-in failed (${res.statusCode}): ${code ?? 'unexpected response'}${desc == null ? '' : ' — $desc'}',
      revoked: code == 'invalid_grant',
      offline: res.statusCode >= 500,
    );
  }

  /// 이 기기에서만 로그아웃한다. Google의 토큰 폐기(revoke)는 프로젝트 전체의 승인을 지워
  /// 다른 기기까지 로그아웃시키므로 부르지 않는다.
  Future<void> signOut() async {
    await tokens.delete();
    _refresh = null;
    _access = null;
  }

  static String _random(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final r = Random.secure();
    return [for (var i = 0; i < length; i++) chars[r.nextInt(chars.length)]].join();
  }
}
