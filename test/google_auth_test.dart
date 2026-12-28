import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:notes2hub/auth/token_store.dart';
import 'package:notes2hub/drive/google_auth.dart';

void main() {
  late MemoryTokenStore tokens;
  late List<Map<String, String>> posts;
  http.Response Function(Map<String, String> body)? respond;

  GoogleAuth make() => GoogleAuth(
    clientId: 'cid',
    clientSecret: 'sec',
    tokens: tokens,
    client: MockClient((req) async {
      posts.add(req.bodyFields);
      return respond!(req.bodyFields);
    }),
  );

  setUp(() {
    tokens = MemoryTokenStore();
    posts = [];
    respond = (_) => http.Response('{"access_token":"at","expires_in":3600,"refresh_token":"rt","scope":"${GoogleAuth.scope}"}', 200);
  });

  test('sign-in: loopback redirect, PKCE and state; only the refresh token is stored', () async {
    final auth = make();
    late Map<String, String> q;
    final ok = await auth.signIn(
      donePage: 'done <b>',
      openBrowser: (url) async {
        q = url.queryParameters;
        final back = Uri.parse(q['redirect_uri']!);
        // 다른 프로그램이 보낸 요청은 무시한다.
        expect((await http.get(back.replace(queryParameters: {'state': 'wrong', 'code': 'evil'}))).statusCode, 404);
        final page = await http.get(back.replace(queryParameters: {'state': q['state'], 'code': 'good'}));
        expect(page.body, contains('done &lt;b&gt;'));
      },
    );
    expect(ok, isTrue);
    expect(q['scope'], GoogleAuth.scope);
    expect(q['access_type'], 'offline');
    final post = posts.single;
    expect(post['code'], 'good');
    expect(base64Url.encode(sha256.convert(ascii.encode(post['code_verifier']!)).bytes).replaceAll('=', ''), q['code_challenge']);
    expect(await tokens.read(), 'rt');
    expect(await auth.accessToken(), 'at');
    expect(posts.length, 1, reason: '받은 액세스 토큰을 그대로 쓴다');
  });

  test('cancelling and denial leave nothing behind', () async {
    final auth = make();
    expect(await auth.signIn(donePage: '', openBrowser: (_) async {}, cancelled: Future.value()), isFalse);
    await expectLater(
      auth.signIn(
        donePage: '',
        openBrowser: (url) async {
          final q = url.queryParameters;
          await http.get(Uri.parse(q['redirect_uri']!).replace(queryParameters: {'state': q['state'], 'error': 'access_denied'}));
        },
      ),
      throwsA(isA<GoogleAuthException>()),
    );
    expect(await tokens.read(), isNull);
    expect(auth.signedIn, isFalse);
  });

  test('concurrent calls refresh once; invalidateAccess forces a new token', () async {
    await tokens.write('rt');
    final auth = make();
    await auth.load();
    expect(await Future.wait([auth.accessToken(), auth.accessToken()]), ['at', 'at']);
    expect(posts.length, 1);
    auth.invalidateAccess();
    await auth.accessToken();
    expect(posts.length, 2);
  });

  test('invalid_grant means sign in again; a server error does not', () async {
    await tokens.write('rt');
    final auth = make();
    await auth.load();
    respond = (_) => http.Response('{"error":"invalid_grant"}', 400);
    await expectLater(auth.accessToken(), throwsA(isA<GoogleAuthException>().having((e) => e.revoked, 'revoked', isTrue)));
    respond = (_) => http.Response('oops', 503);
    await expectLater(
      auth.accessToken(),
      throwsA(isA<GoogleAuthException>().having((e) => (e.revoked, e.offline), 'kind', (false, true))),
    );
  });
}
