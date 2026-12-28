import 'dart:convert';

/// 동기화 데이터의 형식 번호. **예전 앱이 읽거나 쓰면 데이터가 망가지는 변경**을 할 때만 올린다.
/// 원격의 번호가 이보다 크면 이 앱은 읽지도 쓰지도 않고 업데이트를 요구한다.
/// (frontmatter에 항목을 더하는 정도는 올리지 않아도 된다 — 모르는 항목은 [Note.extra]가 보존한다.)
const kDataFormat = 1;

/// "1.10.0" > "1.9.2"처럼 숫자로 비교한다. 빌드 번호와 시험판 꼬리는 무시한다.
int compareVersions(String a, String b) {
  List<int> parts(String v) => [
    for (final p in v.split(RegExp(r'[+-]')).first.split('.')) int.tryParse(p) ?? 0,
  ];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// GitHub 저장소에 남기는 "Google Drive로 옮겼음" 표시. 다른 기기는 이것을 보면 GitHub 동기화를 멈추고
/// Drive로 옮겨 가야 한다.
class MoveMarker {
  const MoveMarker({
    required this.format,
    required this.appVersion,
    required this.movedAt,
    required this.device,
    required this.accountHint,
    required this.driveFolder,
    this.baseCommit,
  });

  static const path = '.notes2hub/moved.json';

  /// 예전 버전 앱을 위한 안내 메모의 파일. 예전 앱은 표시 파일을 모르므로 메모로 알린다.
  static const noticeId = 'notes2hub-moved';
  static const noticePath = 'notes/$noticeId.md';

  final int format;
  final String appVersion;
  final DateTime movedAt;
  final String device;

  /// 어느 Google 계정인지 알아볼 만큼만 남긴 주소 (`j***@gmail.com`).
  final String accountHint;

  /// 옮겨 간 Drive 폴더 id. 다른 계정으로 로그인했는지 가려내는 데 쓴다.
  final String driveFolder;

  /// 이 커밋의 내용이 Drive로 옮겨졌다. 다른 기기는 이 시점과 비교해 자기만의 변경을 가려낸다.
  final String? baseCommit;

  String encode() => '${const JsonEncoder.withIndent('  ').convert({
    'movedTo': 'google-drive',
    'format': format,
    'appVersion': appVersion,
    'movedAt': movedAt.toUtc().toIso8601String(),
    'device': device,
    'account': accountHint,
    'driveFolder': driveFolder,
    'baseCommit': ?baseCommit,
  })}\n';

  /// 표시가 아니거나 깨졌으면 null.
  static MoveMarker? decode(String? text) {
    if (text == null) return null;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['movedTo'] != 'google-drive') return null;
      return MoveMarker(
        format: j['format'] as int? ?? 1,
        appVersion: j['appVersion'] as String? ?? '',
        movedAt: DateTime.tryParse(j['movedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
        device: j['device'] as String? ?? '',
        accountHint: j['account'] as String? ?? '',
        driveFolder: j['driveFolder'] as String? ?? '',
        baseCommit: j['baseCommit'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  static String maskEmail(String email) {
    final at = email.indexOf('@');
    return at < 1 ? '***' : '${email[0]}***${email.substring(at)}';
  }
}
