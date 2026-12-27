/// 브라우저 로그인(Device Flow)에 쓰는 GitHub OAuth App의 Client ID.
/// 비밀이 아니다(Device Flow는 Client Secret을 쓰지 않는다). 어떻게 빌드해도 브라우저 로그인이 되도록
/// 기본값을 코드에 둔다. 다른 OAuth App을 쓰려면 `--dart-define=NOTES2HUB_GITHUB_CLIENT_ID=<id>`.
const kGitHubClientId = _override == '' ? _default : _override;

// CI는 저장소 변수가 없으면 빈 값을 넘긴다 — fromEnvironment의 defaultValue로는 빈 값을 못 거른다.
const _override = String.fromEnvironment('NOTES2HUB_GITHUB_CLIENT_ID');
const _default = 'Ov23likGzMiPXtML33wD';
