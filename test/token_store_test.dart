import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes2hub/auth/token_store.dart';
import 'package:notes2hub/sync/libgit2_engine.dart';

class _FakeStorage extends Fake implements FlutterSecureStorage {
  final values = <String, String>{};
  bool failWrites = false;

  @override
  dynamic noSuchMethod(Invocation i) {
    final key = i.namedArguments[#key] as String;
    switch (i.memberName) {
      case #read:
        return Future<String?>.value(values[key]);
      case #write:
        if (failWrites) return Future<void>.error(Exception('write failed'));
        values[key] = i.namedArguments[#value] as String;
        return Future<void>.value();
      case #delete:
        values.remove(key);
        return Future<void>.value();
    }
    return super.noSuchMethod(i);
  }
}

void main() {
  late _FakeStorage own, legacy;
  late SecureTokenStore store;
  setUp(() {
    own = _FakeStorage();
    legacy = _FakeStorage();
    store = SecureTokenStore.withStorage(own, legacy: legacy);
  });

  test('a token in the shared legacy item is copied once and the legacy item is left alone', () async {
    legacy.values['github_token'] = 'old';
    expect(await store.read(), 'old');
    expect(own.values['github_token'], 'old');
    expect(legacy.values['github_token'], 'old');

    legacy.values.clear(); // 다른 앱이 로그아웃해도
    expect(await store.read(), 'old');
  });

  test('the own item wins, and writes/deletes never touch the legacy item', () async {
    legacy.values['github_token'] = 'other app';
    await store.write('mine');
    expect(await store.read(), 'mine');
    await store.delete();
    expect(legacy.values['github_token'], 'other app');
  });

  test('a failed copy still returns the token', () async {
    legacy.values['github_token'] = 'old';
    own.failWrites = true;
    expect(await store.read(), 'old');
  });

  test('only a refused token counts as an auth failure; 403 and digits inside a hash do not', () {
    expect(syncFailure('unexpected http status code: 401').authFailed, isTrue);
    expect(syncFailure('too many redirects or authentication replays').authFailed, isTrue);
    expect(syncFailure('unexpected http status code: 403').authFailed, isFalse);
    expect(syncFailure('object not found - a401f3').authFailed, isFalse);
    expect(syncFailure('failed to resolve address for github.com').offline, isTrue);
  });
}
