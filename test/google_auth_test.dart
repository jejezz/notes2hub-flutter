import 'dart:async';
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
  late List<Duration> sleeps;
  http.Response Function(Map<String, String> body)? respond;

  GoogleAuth make() => GoogleAuth(
    clientId: 'cid',
    clientSecret: 'sec',
    tokens: tokens,
    sleep: (d) async => sleeps.add(d),
    client: MockClient((req) async {
      posts.add(req.bodyFields);
      return respond!(req.bodyFields);
    }),
  );

  setUp(() {
    tokens = MemoryTokenStore();
    posts = [];
    sleeps = [];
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

  group('device code (Android, iOS)', () {
    const device = '{"device_code":"dc","user_code":"ABC-DEF-GHI","verification_url":"https://www.google.com/device","expires_in":1800,"interval":5}';
    const granted = '{"access_token":"at","expires_in":3600,"refresh_token":"rt","scope":"${GoogleAuth.scope}"}';
    http.Response error(String code, int status) => http.Response('{"error":"$code"}', status);

    /// 코드 요청 뒤의 확인에 차례로 [replies]를 준다.
    void script(List<http.Response> replies) =>
        respond = (b) => b.containsKey('device_code') ? replies.removeAt(0) : http.Response(device, 200);

    test('shows the code, keeps asking until approved and stores only the refresh token', () async {
      script([error('authorization_pending', 428), error('slow_down', 403), http.Response('oops', 503), http.Response(granted, 200)]);
      final auth = make();
      GoogleDeviceCode? shown;
      expect(await auth.signInDevice(showCode: (c) => shown = c), isTrue);
      expect(shown!.userCode, 'ABC-DEF-GHI');
      expect(shown!.verificationUrl, Uri.parse('https://www.google.com/device'));
      expect(posts.first, {'client_id': 'cid', 'scope': GoogleAuth.scope});
      expect(posts.last, {
        'client_id': 'cid', 'client_secret': 'sec', 'device_code': 'dc',
        'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
      });
      expect(sleeps.map((d) => d.inSeconds), [5, 5, 10, 10], reason: 'slow_down 뒤에는 더 뜸하게 묻는다');
      expect(await tokens.read(), 'rt');
      expect(await auth.accessToken(), 'at');
    });

    test('denial, expiry and a missing permission leave nothing behind', () async {
      for (final (reply, message) in [
        (error('access_denied', 403), 'access_denied'),
        (error('expired_token', 400), 'expired'),
        (http.Response('{"access_token":"at","refresh_token":"rt","scope":"openid"}', 200), 'permission'),
        (error('invalid_client', 401), 'invalid_client'),
      ]) {
        script([reply]);
        final auth = make();
        await expectLater(
          auth.signInDevice(showCode: (_) {}),
          throwsA(isA<GoogleAuthException>().having((e) => '$e', 'message', contains(message))),
        );
        expect(await tokens.read(), isNull);
        expect(auth.signedIn, isFalse);
      }
    });

    test('cancelling stops at once, even while an approval is on its way', () async {
      final cancel = Completer<void>();
      respond = (b) {
        if (!b.containsKey('device_code')) return http.Response(device, 200);
        cancel.complete(); // 확인하는 사이 사용자가 닫았다.
        return http.Response(granted, 200);
      };
      expect(await make().signInDevice(showCode: (_) {}, cancelled: cancel.future), isFalse);
      expect(await tokens.read(), isNull);
    });

    test('coming back to the app checks without waiting', () async {
      script([http.Response(granted, 200)]);
      final auth = GoogleAuth(
        clientId: 'cid', clientSecret: 'sec', tokens: tokens,
        sleep: (_) => Completer<void>().future,
        client: MockClient((req) async => respond!(req.bodyFields)),
      );
      final wake = Completer<void>();
      final done = auth.signInDevice(showCode: (_) {}, wake: () => wake.future);
      wake.complete();
      expect(await done, isTrue);
    });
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
