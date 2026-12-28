# Google Drive 동기화 설정 (개발자가 한 번만)

앱에 넣을 **OAuth 클라이언트**를 만드는 절차다. 앱 사용자는 이 과정이 필요 없고 Google 로그인만 하면 된다.
값이 없는 빌드에서는 Drive 기능이 꺼지고 예전 GitHub 동기화만 동작한다.

화면 이름은 바뀔 수 있다. 확인일: 2026-12-28.

## 1. 프로젝트와 API

1. <https://console.cloud.google.com/projectcreate> 에서 프로젝트를 만든다 (예: `notes2hub`).
2. 그 프로젝트를 고른 상태로 <https://console.cloud.google.com/apis/library/drive.googleapis.com> 에서 **Google Drive API → 사용(Enable)**.

## 2. 동의 화면 (Google Auth Platform)

<https://console.cloud.google.com/auth/overview> 에서 **시작하기**:

| 항목 | 값 |
|---|---|
| 앱 이름 | `Notes2Hub` |
| 사용자 지원 이메일 | 본인 주소 |
| 대상(Audience) | **외부(External)** |
| 연락처 | 본인 주소 |

그다음 **데이터 액세스(Data access) → 범위 추가**에서 하나만 넣는다:

```
https://www.googleapis.com/auth/drive.file
```

앱이 만든 파일만 보는 **민감하지 않은** 범위라 Google의 앱 심사가 필요 없다. `drive`나 `drive.readonly`를 넣으면
심사 대상이 되므로 넣지 않는다.

### 브랜딩(Branding) — 게시하려면 먼저 채운다

| 항목 | 값 |
|---|---|
| 로고 | **비워 둔다** (게시된 앱에 올리면 확인 절차가 필요해진다) |
| 홈페이지 | `https://c-a3f19c04.rtc.zoomon.art/repos/en/apps/notes2hub/` |
| 개인정보처리방침 | `https://c-a3f19c04.rtc.zoomon.art/repos/en/apps/notes2hub/privacy/` |
| 서비스 약관 | `https://c-a3f19c04.rtc.zoomon.art/repos/en/apps/notes2hub/terms/` |
| 승인된 도메인 | `zoomon.art` |

세 페이지의 소스는 `introduce-public-repos` 저장소의 `content/apps/notes2hub*.json`이다. 앱이 다루는 데이터가 바뀌면
방침도 함께 고친다. 한국어 페이지는 주소에서 `/en`을 뺀 것이다.

## 3. 게시 상태를 "프로덕션"으로 — 꼭 해야 한다

**대상(Audience) → 앱 게시(Publish app)**. "테스트" 상태로 두면 **로그인이 7일마다 풀리고**, 테스트 사용자로 등록한
계정만 로그인할 수 있다. 이미 테스트 상태에서 로그인했다면 게시한 뒤 다시 로그인한다.

앱 이름·로고를 동의 화면에 정식으로 표시하려면 별도의 브랜드 확인이 필요하지만, 하지 않아도 동작한다.

## 4. 클라이언트 만들기

**클라이언트(Clients) → 클라이언트 만들기** → 애플리케이션 유형 **데스크톱 앱(Desktop app)** → 이름 `Notes2Hub`.

- Windows·macOS·Linux가 이 클라이언트 하나를 함께 쓴다. 리디렉션 URI는 등록하지 않는다(앱이 `http://127.0.0.1:<임의 포트>`를 쓴다).
- **클라이언트 보안 비밀번호(secret)는 만들 때 한 번만 보인다.** 바로 아래 5번에 옮긴다. 놓쳤으면 같은 화면에서
  새 비밀번호를 추가한다.

### Android·iOS용 클라이언트

**같은 프로젝트**에서 유형 **TVs and Limited Input devices** → 이름 `Notes2Hub Device`로 하나 더 만든다. 앱에 뜬 코드를
Google 페이지에 넣어 로그인한다. 폰을 쓰지 않으면 만들지 않아도 된다.

- Google은 데스크톱이 쓰는 loopback 방식을 폰에서는 지원하지 않는다. 이 유형은 `drive.file`을 지원하고, 서명 키(SHA-1)를
  등록할 필요가 없으며, Google Play 서비스가 없는 기기에서도 된다. 원래 TV처럼 입력이 불편한 기기용 유형이다.
- secret은 여기서도 만들 때 한 번만 보인다.
- **먼저 확인할 것:** PC에서 만든 메모가 폰에서 보이는지. `drive.file`의 범위가 프로젝트인지 클라이언트인지 Google 문서에 없다.

## 5. 값 넣기

**로컬 빌드** — 저장소 폴더의 `dart_defines.local.json`(git 제외 파일)에 넣는다. 파일이 없으면
`dart_defines.local.example.json`을 복사한다.

값은 비공개 저장소 `jejezz/app-build-secrets` 한 곳에 보관하고, PC마다 손으로 넣지 않고 받아 쓴다(Daylight Tube와 같은 방식).
`gh auth login`이 되어 있어야 한다.

```bash
bash tool/build_secrets.sh push   # 값을 넣거나 고친 PC에서
bash tool/build_secrets.sh pull   # 다른 PC에서 (값이 바뀐 뒤에는 pull --force)
```

`tool/flutter_local.sh`는 파일이 없으면 스스로 받는다.

```json
{
  "NOTES2HUB_GOOGLE_CLIENT_ID": "….apps.googleusercontent.com",
  "NOTES2HUB_GOOGLE_CLIENT_SECRET": "…",
  "NOTES2HUB_GOOGLE_DEVICE_CLIENT_ID": "….apps.googleusercontent.com",
  "NOTES2HUB_GOOGLE_DEVICE_CLIENT_SECRET": "…"
}
```

`DEVICE`가 붙은 두 값은 Android·iOS 빌드에만 쓰인다. 비어 있으면 그 빌드에서 Drive가 꺼진다.

실행은 `tool/flutter_local.sh run -d windows`, 또는:

```powershell
flutter run -d windows --dart-define-from-file=dart_defines.local.json
```

**배포(CI)** — GitHub 저장소 시크릿에 같은 이름으로 넣는다. 명령이 값을 물어보므로 셸 기록에 남지 않는다.

```powershell
gh secret set NOTES2HUB_GOOGLE_CLIENT_ID
```

```powershell
gh secret set NOTES2HUB_GOOGLE_CLIENT_SECRET
```

릴리스에 Android APK가 들어가므로 `NOTES2HUB_GOOGLE_DEVICE_CLIENT_ID`와 `NOTES2HUB_GOOGLE_DEVICE_CLIENT_SECRET`도 넣는다. 없으면 `build-android`가 멈춘다.

클라이언트의 secret은 배포한 실행 파일에서 꺼낼 수 있어 진짜 비밀은 아니다(그래서 데스크톱은 PKCE를 함께 쓴다).
그래도 공개 저장소에는 커밋하지 않는다.

## 6. 확인

1. 설정 → **Google 계정으로 로그인**(GitHub를 쓰던 기기는 **Google Drive로 옮기기**).
2. 브라우저에서 승인하면 앱이 자동으로 이어진다. 폰은 앱에 뜬 코드를 Google 페이지에 넣고 승인한다.
3. Drive에 `Notes2Hub` 폴더가 생기고 그 안에 `notes/`, `assets/`, `notes2hub.json`이 보인다.

| 증상 | 원인 |
|---|---|
| 설정에 Google Drive가 안 보임 | 빌드에 값이 없음 (5번) |
| `client_secret is missing` | secret을 넣지 않음 (5번) |
| 폰에서 `invalid_client` | 유형이 TVs and Limited Input devices가 아니거나 secret이 틀림 (4번) |
| `redirect_uri_mismatch` | 유형이 데스크톱 앱이 아님 (4번) |
| `access_denied` / 테스트 중이라는 안내 | 게시하지 않음 (3번) |
| 7일마다 다시 로그인 | 게시하지 않음 (3번) |
| `accessNotConfigured` | Drive API를 켜지 않음 (1번) |
