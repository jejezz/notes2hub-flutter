import 'dart:convert';

import 'package:flutter/services.dart';

/// Google 로그인에 쓰는 OAuth 클라이언트. 데스크톱은 종류 **데스크톱 앱**, Android·iOS는
/// **TVs and Limited Input devices**(코드 입력)를 쓴다. 만드는 방법은 docs/GOOGLE_DRIVE_SETUP.md.
///
/// 값은 저장소에 커밋하지 않는다. 에셋 `google_clients.json`은 저장소에서는 비어 있고, 빌드할 때
/// 변환기(`tool/google_client_asset`)가 값을 넣는다 — 어떻게 빌드해도 들어간다.
/// 값이 없는 빌드에서는 Drive 기능이 꺼지고 기존 GitHub 동기화만 동작한다.
class GoogleClient {
  const GoogleClient(this.id, this.secret);

  final String id;
  final String secret;

  bool get configured => id.isNotEmpty;

  static Future<GoogleClient> load({required bool desktop, AssetBundle? bundle}) async {
    final json = jsonDecode(await (bundle ?? rootBundle).loadString('assets/config/google_clients.json')) as Map;
    final prefix = desktop ? '' : 'DEVICE_';
    return GoogleClient('${json['${prefix}CLIENT_ID'] ?? ''}', '${json['${prefix}CLIENT_SECRET'] ?? ''}');
  }
}
