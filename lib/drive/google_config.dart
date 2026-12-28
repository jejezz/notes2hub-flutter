/// Google 로그인에 쓰는 OAuth 클라이언트. 데스크톱은 종류 **데스크톱 앱**, Android·iOS는
/// **TVs and Limited Input devices**(코드 입력)를 쓴다. 만드는 방법은 docs/GOOGLE_DRIVE_SETUP.md.
///
/// Client ID는 비밀이 아니지만 Client Secret은 저장소에 커밋하지 않는다 — 모두 빌드할 때
/// `--dart-define`으로 넣는다(배포는 저장소 시크릿, 로컬은 git 제외 파일 `dart_defines.local.json`).
/// 값이 없는 빌드에서는 Drive 기능이 꺼지고 기존 GitHub 동기화만 동작한다.
const kGoogleClientId = String.fromEnvironment('NOTES2HUB_GOOGLE_CLIENT_ID');
const kGoogleClientSecret = String.fromEnvironment('NOTES2HUB_GOOGLE_CLIENT_SECRET');
const kGoogleDeviceClientId = String.fromEnvironment('NOTES2HUB_GOOGLE_DEVICE_CLIENT_ID');
const kGoogleDeviceClientSecret = String.fromEnvironment('NOTES2HUB_GOOGLE_DEVICE_CLIENT_SECRET');
