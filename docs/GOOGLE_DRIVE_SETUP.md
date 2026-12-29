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

**값은 비공개 저장소 `jejezz/app-build-secrets`의 `notes2hub-flutter/dart_defines.local.json` 한 곳에 보관한다**(Daylight Tube와 같은 방식).

**빌드할 때는 아무것도 하지 않아도 된다.** `flutter run`·`flutter build`, IDE, Xcode, Gradle, Visual Studio, Taskbench 어느 것으로
빌드해도 에셋 변환기 `tool/google_client_asset`(`pubspec.yaml`의 `transformers`)이 값을 `assets/config/google_clients.json`에 넣고,
앱은 켤 때 그것을 읽는다. `--dart-define`은 필요 없다. 값을 찾는 순서:

1. 저장소 폴더의 `dart_defines.local.json` (git 제외 파일)
2. 환경 변수 `DART_DEFINES_LOCAL_JSON` (파일의 내용) — GitHub Actions용
3. 비공개 저장소 — `origin`과 같은 주소·같은 인증으로 git이 받아 1번 파일로 남긴다

값을 구하지 못하면 release·profile 빌드는 멈춘다. debug 빌드와 시험은 값 없이 계속하고, 그 앱에서는 Drive가 꺼진다. 값 없이
release를 빌드하려면 환경 변수 `GOOGLE_CLIENT_OPTIONAL=1`. 네 값이 모두 있어야 한다(`DEVICE`가 붙은 두 값은 Android·iOS가 쓴다).

값을 처음 넣거나 고칠 때 (`gh auth login`이 되어 있어야 한다):

```bash
cp dart_defines.local.example.json dart_defines.local.json        # 처음 한 번. 값을 채운다
bash tool/build_secrets.sh push                                   # 고친 PC에서 비공개 저장소로
gh secret set DART_DEFINES_LOCAL_JSON < dart_defines.local.json   # 배포(CI)용. 바꿀 때마다 다시 한다
bash tool/build_secrets.sh pull --force                           # 이미 파일이 있는 다른 PC에서
```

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
