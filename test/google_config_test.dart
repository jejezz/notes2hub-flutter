// 빌드할 때 에셋에 들어간 Google 로그인 값을 읽는다 (tool/google_client_asset).

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes2hub/drive/google_config.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.json);
  final Map<String, String> json;

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(utf8.encode(jsonEncode(json)));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('데스크톱과 폰은 서로 다른 클라이언트를 읽는다', () async {
    Future<GoogleClient> load(bool desktop) => GoogleClient.load(
          desktop: desktop,
          bundle: _Bundle({
            'CLIENT_ID': 'desk', 'CLIENT_SECRET': 's1', //
            'DEVICE_CLIENT_ID': 'dev', 'DEVICE_CLIENT_SECRET': 's2',
          }),
        );
    final desktop = await load(true), phone = await load(false);
    expect((desktop.id, desktop.secret), ('desk', 's1'));
    expect((phone.id, phone.secret), ('dev', 's2'));
  });

  test('값이 없는 빌드에서는 Drive를 쓸 수 없다', () async {
    expect((await GoogleClient.load(desktop: true, bundle: _Bundle({}))).configured, isFalse);
  });

  test('에셋이 앱에 들어 있다', () => expect(GoogleClient.load(desktop: true), completes));
}
