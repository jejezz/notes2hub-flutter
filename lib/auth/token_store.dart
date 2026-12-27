import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 액세스 토큰은 OS 보안 저장소에만 둔다 — 파일·로그·설정에 남기지 않는다.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class SecureTokenStore implements TokenStore {
  /// [key]는 키체인 항목 이름. 테스트는 반드시 다른 이름을 써야 한다 — 같은 이름이면
  /// 실제 앱에 저장된 사용자의 로그인 토큰을 지워 버린다.
  SecureTokenStore({this.key = 'github_token'})
      : _storage = Platform.isMacOS ? _macStorage : const FlutterSecureStorage(),
        _legacy = Platform.isMacOS ? _macLegacyStorage : null;

  @visibleForTesting
  SecureTokenStore.withStorage(this._storage, {this._legacy, this.key = 'github_token'});

  /// macOS 키체인 항목의 서비스 이름. 플러그인 기본값은 모든 Flutter 앱이 똑같아서, 같은 키를 쓰는
  /// 다른 앱이 로그아웃하면 이 앱의 토큰까지 지워진다 — 반드시 앱 고유 이름을 쓴다.
  static const macServiceName = 'art.zoomon.notes2hub';

  // 데이터 보호 키체인은 keychain-access-groups 권한(프로비저닝 프로파일)이 필요하다.
  // 이 앱은 키체인을 공유하지 않으므로 기존 키체인을 쓴다.
  static const _macStorage = FlutterSecureStorage(
    mOptions: MacOsOptions(accountName: macServiceName, usesDataProtectionKeychain: false),
  );

  /// v0.5.0까지 쓰던 자리(플러그인 기본 서비스 이름).
  static const _macLegacyStorage = FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));

  final String key;
  final FlutterSecureStorage _storage;
  final FlutterSecureStorage? _legacy;

  /// 새 자리에 없으면 예전 자리에서 옮겨 온다. 예전 항목은 다른 앱(Daylight Tube)도 쓰고 있을 수 있어
  /// 지우지 않는다.
  @override
  Future<String?> read() async {
    final token = await _storage.read(key: key);
    if (token != null || _legacy == null) return token;
    final old = await _legacy.read(key: key);
    if (old == null) return null;
    try {
      await _storage.write(key: key, value: old);
    } catch (_) {
      // 옮기지 못해도 이번 실행에는 쓸 수 있다. 다음 실행 때 다시 옮긴다.
    }
    return old;
  }

  @override
  Future<void> write(String token) => _storage.write(key: key, value: token);

  @override
  Future<void> delete() => _storage.delete(key: key);
}

class MemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;

  @override
  Future<void> delete() async => _token = null;
}
