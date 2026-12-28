<!-- From jejezz/application-release-templates common/tool/readme @ conventions-v1.
     tool/readme/init_readme.py가 만든 파일입니다 — conventions/readme-guide.md 참고.
     {{TODO: …}}를 모두 채우십시오. 하나라도 남아 있으면 tool/readme/check_readme.py가 실패합니다. -->

<p align="center">
  <img src="assets/icon/app_icon.png" width="128" alt="Notes2Hub 아이콘">
</p>

<h1 align="center">Notes2Hub</h1>

<p align="center">
  <b>내 Google Drive</b>로 동기화하는 Markdown 메모 앱 — 서버나 구독 없이 여러 PC에서 이어서 씁니다.
</p>

<p align="center">
  <a href="https://github.com/jejezz/notes2hub-flutter/releases/latest"><img src="https://img.shields.io/github/v/release/jejezz/notes2hub-flutter?style=flat-square&color=4c9dff" alt="최신 릴리스"></a>
  <a href="https://github.com/jejezz/notes2hub-flutter/releases"><img src="https://img.shields.io/github/downloads/jejezz/notes2hub-flutter/total?style=flat-square&color=7c5cff" alt="다운로드"></a>
  <img src="https://img.shields.io/badge/platform-macOS%20%C2%B7%20Windows%20%C2%B7%20Linux%20%C2%B7%20Android-34d399?style=flat-square" alt="macOS · Windows · Linux · Android">
  <img src="https://img.shields.io/badge/built%20with-Flutter-02569b?style=flat-square" alt="Flutter">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/jejezz/notes2hub-flutter?style=flat-square" alt="MIT 라이선스"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>한국어</b>
</p>

<p align="center">
  <img src="docs/screenshots/demo.gif" width="720" alt="Notes2Hub 데모: 빠른 메모 입력, 편집, 저장">
</p>

## 기능

- **내 메모, 내 Google Drive** — Google 계정으로 로그인하면 끝입니다. 메모 하나가 내 Drive의 `Notes2Hub` 폴더에 있는 Markdown 파일 하나(`notes/<id>.md`)라서, 앱이 없어도 메모를 읽을 수 있습니다. 앱은 자기가 만든 파일만 볼 수 있습니다.
- **GitHub에서 옮기기** — v0.6까지 GitHub 저장소로 동기화하던 메모는 설정의 *Google Drive로 옮기기*로 한 번에 옮깁니다. 다른 기기는 앱을 업데이트하면 이어서 옮기라고 안내합니다.
- **저장과 동기화는 별개** — *저장*(⌘S)은 로컬 파일에만 씁니다. *동기화*(⇧⌘S)가 Google Drive와 주고받습니다. 기본은 수동이고, 저장 30초 뒤 자동으로 바꿀 수 있습니다.
- **여러 PC에서 안전하게** — 시작할 때, 창으로 돌아올 때, 5분마다 가져옵니다. 두 PC에서 같은 메모를 고치면 원격 내용이 본 메모가 되고 내 내용은 "(충돌 …)" 사본으로 남습니다 — 덮어쓰는 일도, 충돌 표시를 직접 지우는 일도 없습니다.
- **목록이 아닌 보드** — 빠른 메모 입력창(쓰고 Enter)과 날짜별 카드, 이미지 표지, 메모별 동기화 상태. 카드를 열면 미리보기가 있는 전체 화면 Markdown 편집기가 열립니다.
- **방해되지 않는 메모 창** — 크기와 위치를 기억하고, 화면 왼쪽·오른쪽 가장자리에 세로로 길게 붙일 수 있습니다. 붙인 상태에서 메모를 열면 편하게 쓰도록 창이 넓어지고, 보드로 돌아오면 다시 좁아집니다.
- **이미지** — 스크린샷을 붙여넣거나, 파일을 끌어다 놓거나, 골라서 넣습니다. 1MiB 이상이면 저장소가 커지지 않게 JPEG로 줄입니다(품질 85 → 50, 그다음 작은 크기). 투명 PNG는 흰 배경이 됩니다.
- **라이트·다크, 한국어·English** — 시스템 설정을 따르거나 툴바에서 고를 수 있습니다

<p align="center">
  <img src="docs/screenshots/home.png" width="360" alt="라이트·다크 보드: 빠른 메모 입력창과 메모 카드">
  <img src="docs/screenshots/detail.png" width="360" alt="Markdown 미리보기가 있는 편집기 (라이트·다크)">
</p>

## 설치

[**Releases**](https://github.com/jejezz/notes2hub-flutter/releases/latest)에서 받습니다.

| OS | 파일 |
|---|---|
| macOS 26.0 이상 (Apple Silicon) | `Notes2Hub-<버전>-macos-arm64.dmg` — 열어서 앱을 Applications 폴더로 끌어다 놓으세요 |
| Windows 10/11 (x64) | `Notes2Hub-<버전>-windows-x64-setup.exe` |
| Linux (x64) | `Notes2Hub-<버전>-linux-x64.tar.gz` — 압축을 풀고 `./install.sh` 실행 (`--remove`로 제거) |
| Android 7.0 이상 (64비트) | `Notes2Hub-<버전>-android-arm64.apk` — 폰에서 열어 설치 ("이 출처의 앱 설치" 허용 필요) |

**Windows:** 설치 프로그램에 아직 코드 서명이 없어서 SmartScreen이 "Windows의 PC 보호" 창을 띄웁니다. **추가 정보 → 실행**을 누르세요.

**폰:** Android 앱은 일반 APK이고 Google Play에는 없습니다(32비트 폰은 지원하지 않습니다). 로그인할 때는 앱에 뜬 코드를 Google 페이지에 입력합니다. iOS 앱은 당분간 릴리스에 포함하지 않습니다 — [docs/MOBILE_RELEASE.md](docs/MOBILE_RELEASE.md).

## 동작 방식

Notes2Hub는 Drive REST API로 파일마다 마지막으로 맞춘 내용과 로컬·원격을 비교해, 바뀐 파일만 주고받습니다. 메모마다 UUID 파일 이름을 쓰기 때문에 두 PC가 같은 파일을 건드리는 일은 거의 없습니다. 권한은 `drive.file` 하나이고, 로그인 정보는 OS 키체인에만 저장됩니다. 동기화 데이터에는 형식 번호와 앱 버전이 들어 있어, 예전 앱이 새 형식의 데이터를 망가뜨리지 않게 막습니다. 예전 GitHub 저장소를 읽고 옮기는 데는 `git2dart`(libgit2)를 씁니다.

## 개발

```bash
flutter pub get
flutter run -d macos
```

Google 로그인에는 OAuth 클라이언트가 필요합니다 — 만드는 방법은 [docs/GOOGLE_DRIVE_SETUP.md](docs/GOOGLE_DRIVE_SETUP.md)에 있습니다. 값은 git에 올라가지 않는 `dart_defines.local.json`에 둡니다. `dart_defines.local.example.json`을 이 이름으로 복사해 채우고 아래 래퍼로 실행하면, 파일이 있을 때만 `--dart-define-from-file`이 붙습니다. 값이 없는 빌드는 예전 GitHub 동기화만 씁니다.

```bash
tool/flutter_local.sh run -d macos
```

macOS 빌드는 Apple Silicon 전용입니다(동봉된 libgit2가 arm64이고 macOS 26이 필요합니다). Linux에서는 OpenSSL 3(`libssl3`)과, 저장된 토큰을 위한 비밀 저장소(gnome-keyring 등, `libsecret-1-0`)가 있어야 합니다. 설계와 결정 기록: [docs/PLAN.md](docs/PLAN.md).

릴리스: `scripts/bump-version.sh patch` → 병합 → `vX.Y.Z` 태그. 그 태그에서 `gh workflow run release.yml --ref vX.Y.Z -f publish=true`를 실행하면(Daylight Taskbench가 실행) CI가 모든 플랫폼을 빌드해서 올립니다. 규칙: [application-release-templates/conventions](https://github.com/jejezz/application-release-templates/tree/main/conventions).

## 크레딧

- 글꼴: [고운돋움](https://github.com/yangheeryu/Gowun-Dodum) (SIL OFL)

## 라이선스

[MIT](LICENSE) © 2026 Jongyun Ahn
