import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../auth/token_store.dart';

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.message, {this.revoked = false, this.offline = false, this.code});

  final String message;

  /// Google이 갱신 토큰을 거절했다 — 다시 로그인해야 한다.
  final bool revoked;
  final bool offline;

  /// Google이 준 오류 코드 (`authorization_pending` 등).
  final String? code;

  @override
  String toString() => message;
}

/// 사용자가 Google 페이지([verificationUrl])에 넣을 코드.
class GoogleDeviceCode {
  const GoogleDeviceCode({required this.userCode, required this.verificationUrl});

  final String userCode;
  final Uri verificationUrl;
}

/// Google 로그인. 데스크톱([signIn])은 기본 브라우저에서 승인하고 `http://127.0.0.1:<port>`로 돌려받는다(PKCE).
/// Google이 loopback을 지원하지 않는 Android·iOS([signInDevice])는 화면의 코드를 Google 페이지에 넣는다. 갱신 토큰만 OS 보안 저장소에 두고, 1시간짜리 액세스 토큰은 메모리에만 둔다.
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
    this.deviceEndpoint = 'https://oauth2.googleapis.com/device/code',
    this.sleep = _sleep,
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  static const scope = 'https://www.googleapis.com/auth/drive.file';

  final String clientId;
  final String clientSecret;
  final TokenStore tokens;
  final String authEndpoint;
  final String tokenEndpoint;
  final String deviceEndpoint;
  final Future<void> Function(Duration) sleep;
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
      await _signedIn(j);
      return true;
    } finally {
      await server.close(force: true);
    }
  }

  /// 코드를 받아 [showCode]로 보여 주고, 사용자가 Google 페이지에 넣고 승인할 때까지 기다린다.
  /// [cancelled]가 끝나면 그만두고 false. [wake]가 주는 Future가 끝나면 기다리지 않고 바로 확인한다
  /// (승인하고 앱으로 돌아왔을 때).
  Future<bool> signInDevice({
    required void Function(GoogleDeviceCode code) showCode,
    Future<void>? cancelled,
    Future<void> Function()? wake,
  }) async {
    var stop = false;
    final cancel = cancelled?.then((_) => stop = true);
    final d = await _post(deviceEndpoint, {'client_id': clientId, 'scope': scope}, expect: 'device_code');
    if (stop) return false;
    final user = d['user_code'], url = d['verification_url'];
    if (user is! String || url is! String) throw const GoogleAuthException('Google returned no sign-in code');
    var interval = (d['interval'] as num?)?.toInt() ?? 5;
    final deadline = DateTime.now().add(Duration(seconds: (d['expires_in'] as num?)?.toInt() ?? 1800));
    showCode(GoogleDeviceCode(userCode: user, verificationUrl: Uri.parse(url)));
    while (DateTime.now().isBefore(deadline)) {
      await Future.any<void>([sleep(Duration(seconds: interval)), ?wake?.call(), ?cancel]);
      if (stop) return false;
      final Map<String, dynamic> j;
      try {
        j = await _token({
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          'device_code': d['device_code'] as String,
        });
      } on GoogleAuthException catch (e) {
        if (stop) return false;
        if (e.code == 'slow_down') interval += 5;
        // 폰에서 브라우저를 오가는 사이 네트워크가 잠깐 끊길 수 있다 — 다음 확인에서 다시 한다.
        if (e.offline || e.code == 'slow_down' || e.code == 'authorization_pending') continue;
        if (e.code == 'expired_token') break;
        if (e.code == 'access_denied') throw const GoogleAuthException('Google: access_denied', code: 'access_denied');
        rethrow;
      }
      if (stop) return false;
      await _signedIn(j);
      return true;
    }
    throw const GoogleAuthException('The code expired. Please try again.', code: 'expired_token');
  }

  /// 로그인으로 받은 토큰을 확인하고 저장한다.
  Future<void> _signedIn(Map<String, dynamic> j) async {
    if (!'${j['scope'] ?? scope}'.split(' ').contains(scope)) {
      throw const GoogleAuthException('Google Drive permission was not granted');
    }
    final refresh = j['refresh_token'];
    if (refresh is! String || refresh.isEmpty) throw const GoogleAuthException('Google returned no refresh token');
    await tokens.write(refresh);
    _refresh = refresh;
    _accept(j);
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

  Future<Map<String, dynamic>> _token(Map<String, String> body) => _post(tokenEndpoint, {
    'client_id': clientId,
    if (clientSecret.isNotEmpty) 'client_secret': clientSecret,
    ...body,
  }, expect: 'access_token');

  /// 성공 응답에는 문자열 [expect]가 있어야 한다.
  Future<Map<String, dynamic>> _post(String endpoint, Map<String, String> body, {required String expect}) async {
    final http.Response res;
    try {
      res = await _client.post(Uri.parse(endpoint), body: body).timeout(timeout);
    } on Exception catch (e) {
      throw GoogleAuthException('Network error: ${e.runtimeType}', offline: true);
    }
    Object? j;
    try {
      j = jsonDecode(res.body);
    } catch (_) {}
    if (res.statusCode == 200 && j is Map<String, dynamic> && j[expect] is String) return j;
    // 응답 본문을 통째로 남기지 않는다 — 오류 코드와 설명만.
    final code = j is Map ? j['error'] ?? j['error_code'] : null, desc = j is Map ? j['error_description'] : null;
    throw GoogleAuthException(
      'Google sign-in failed (${res.statusCode}): ${code ?? 'unexpected response'}${desc == null ? '' : ' — $desc'}',
      revoked: code == 'invalid_grant',
      offline: res.statusCode >= 500,
      code: code is String ? code : null,
    );
  }

  /// 이 기기에서만 로그아웃한다. Google의 토큰 폐기(revoke)는 프로젝트 전체의 승인을 지워
  /// 다른 기기까지 로그아웃시키므로 부르지 않는다.
  Future<void> signOut() async {
    await tokens.delete();
    _refresh = null;
    _access = null;
  }

  static Future<void> _sleep(Duration d) => Future<void>.delayed(d);

  static String _random(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final r = Random.secure();
    return [for (var i = 0; i < length; i++) chars[r.nextInt(chars.length)]].join();
  }
}
