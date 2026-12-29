# Notes2Hub

Conventions: conventions-v1 (jejezz/application-release-templates).

- 아이콘은 밝은 파랑 문서 + "Memo" 글씨 + 오른쪽 아래 고양이 발자국 도장이다(2026-12-18, 규약 icons.md의 "도장 방식"). `python3 tool/icon/make_notes2hub_icon.py`가 만든다. 판은 크림색 단색, Windows·Linux는 판 없이 모양만. 도장은 모든 앱이 같은 크기(마스터 1024px에서 388px)다. 손으로 고치지 않는다. `generate_icons.py`는 공통 파일 사본이라 건드리지 않는다. 고양이 원본·`cat.json`은 쓰지 않는다.

Google Drive로 동기화하는 Markdown 메모 앱(v0.6까지는 GitHub 저장소). 서버/구독 없이 무료로 동작하고, 한 PC에서 쓰다가 다른 PC로 옮겨도 이어서 쓸 수 있다. 설계 전체는 [docs/PLAN.md](docs/PLAN.md).

## 동기화: Google Drive (2026-12-28 전환, docs/PLAN.md §12)
- `lib/drive/`: `google_auth.dart`(데스크톱은 브라우저 + loopback + PKCE, Android·iOS는 코드 입력 — 클라이언트가 따로다. 범위는 `drive.file` 하나 — 넓히면 Google 심사 대상), `drive_api.dart`(REST), `drive_sync_engine.dart`(`SyncEngine` 구현, 파일 단위 3-way MD5 비교, 기준 상태는 `<앱 데이터>/drive_state.json`).
- **원격에 없다고 로컬 메모를 지우지 않는다**: 폴더 id가 바뀌면 기준을 버리고, 파일은 직접 조회해 휴지통인지 확인한 뒤에만 지운다.
- **형식 번호 `kDataFormat`**(`lib/sync/data_format.dart`)은 예전 앱이 읽거나 쓰면 데이터가 망가지는 변경을 할 때만 올린다. 원격이 더 높으면 앱은 읽기·쓰기를 모두 멈추고 업데이트를 요구한다. frontmatter의 모르는 항목은 `Note.extra`가 보존한다.
- **GitHub는 옮기기 전용**: `SyncService.migrateToDrive`. 옮기면 저장소에 `.notes2hub/moved.json`(새 앱용)과 `notes/notes2hub-moved.md`(예전 앱용 안내, 알람으로 뜬다)를 남기고, 선택하면 저장소를 보관(읽기 전용)한다. 새 앱은 표시를 보면 GitHub 동기화를 멈춘다.
- Google Client ID·Secret은 커밋하지 않는다. 원본은 비공개 저장소 `app-build-secrets`이고, 에셋 변환기 `tool/google_client_asset`가 모든 빌드에 넣는다(`--dart-define`을 쓰지 않는다. `assets/config/google_clients.json`에는 값을 적지 않는다). 변환기는 application-release-templates의 사본이라 고치지 않는다. 만드는 법은 [docs/GOOGLE_DRIVE_SETUP.md](docs/GOOGLE_DRIVE_SETUP.md). 값이 없으면 release 빌드는 멈추고, debug 빌드는 예전 GitHub 동기화만 된다.

## 핵심 규칙 (docs/PLAN.md 요약)
- **저장** = 로컬 파일 기록만(git 없음). **동기화** = Drive와 주고받기(예전 GitHub 저장소는 commit + pull(merge) + push). 수동이 기본, 옵션으로 저장 후 30초 자동.
- 메모 1개 = 파일 1개(`notes/<uuid>.md`). 충돌 시 원격을 본 파일로, 로컬은 "충돌 사본"으로 보존 — 사용자에게 묻지 않는다.
- **삭제 = 휴지통**: 파일을 지우지 않고 frontmatter `deleted:`만 붙인다(동기화로 따라감, 30일 뒤 앱 시작 때 완전 삭제). **버전 기록** = Drive 파일의 버전 + 이 기기에 남은 예전 git 커밋(`SyncService.history`/`versionContent`), 동기화한 시점만 남는다.
- **알람** = frontmatter `remind:`(UTC). 앱이 켜져 있을 때 `ReminderService`가 15초마다 확인해 시각이 지난 메모를 대화상자로 띄운다(확인=알람 삭제, 10분 뒤=미루기). 꺼져 있던 사이 지난 알람은 켤 때 나온다. Android·iOS·macOS는 `ReminderScheduler`(flutter_local_notifications)가 앞으로 올 알람을 OS에 예약해 앱이 꺼져 있어도 울린다(UTC 절대 시각, 알림 권한은 알람이 처음 생길 때 요청). Windows·Linux는 플러그인에 예약 알림이 없어 앱 안 알람만.
- 전부 공유(선택적 공유 없음). 에디터는 Markdown 편집 + 미리보기.
- 창: 크기·위치 기억, 화면 좌/우 가장자리 **도킹**(세로로 길게), 도킹된 상태에서 메모를 열면 폭을 **자동 확장**했다가 보드로 돌아오면 복원 (`lib/window/window_layout.dart`, 좁은 창 레이아웃 포함).
- **제목 표시줄**: 규약 `title-bar.md` 적용(2026-12-28). OS가 그리는 제목 표시줄을 앱 바와 같은 색으로 잇고 제목은 숨긴다(`lib/window/title_bar_style.dart`, `windows/runner/title_bar.*`, `MainFlutterWindow.swift`의 `TitleBarStyle`, macOS는 실기기 확인(2026-12-29), Linux는 그대로). 파일을 여는 앱이 아니라서 앱 바와 창 제목에는 앱 이름만 둔다. `FocusTint`는 다시 넣지 않는다.
- UI: 시작 화면 = 카드 **보드**(빠른 메모 입력창 + 날짜별 masonry 카드 + 동기화 칩), 카드를 열면 **전체 화면 편집 페이지**(←/Esc로 복귀). 보드·편집기 코드는 `lib/screens/board_view.dart`, `notes_screen.dart`.
- **통합 테스트(`-d macos`)는 실제 앱의 키체인·컨테이너를 공유한다** — 테스트 전용 키/임시 폴더만 쓸 것.
- 이미지 1MiB 이상이면 JPEG로 자동 변환(GIF/움직이는 이미지는 변환 없이 거부). 첨부는 `assets/`, 메모에서는 `../assets/<파일>`로 참조.
- **macOS 앱 샌드박스는 끈다**(v0.7.0부터, 다른 앱과 같다. 켜면 앱이 받은 업데이트 DMG를 Gatekeeper가 막는다). 다시 켜면 데이터 위치가 바뀐다. v0.6까지의 메모·설정은 `lib/notes/sandbox_migration.dart`가 컨테이너에서 복사한다.
- git 엔진은 `SyncEngine` 인터페이스 뒤에 둔다: git2dart(libgit2, 기본) → 실패 시 git CLI(데스크톱)/REST API(모바일).
- **macOS는 Apple Silicon + macOS 26.0+ 전용** (git2dart 동봉 libgit2가 arm64·minos 26.0). DMG 이름은 `macos-arm64`. Intel/구형 macOS가 필요해지면 `GitCliEngine` 추가.
- 소스 repo(`notes2hub-flutter`)와 메모 데이터 repo(`notes2hub-data` 등)는 별개.
- 토큰은 보안 저장소에만, 로그/파일 금지.
- GitHub OAuth App의 Client ID는 비밀이 아니므로 코드 기본값(`lib/github/github_config.dart`)으로 커밋한다 — 어떻게 빌드해도 브라우저 로그인이 된다. 다른 값을 쓸 때만 `--dart-define=NOTES2HUB_GITHUB_CLIENT_ID`(배포는 repo 변수·시크릿)로 덮어쓴다. **Client Secret, 토큰, 서명 키 같은 비밀 값은 커밋하지 않는다.**

## 현재 단계
Phase 0(뼈대 + macOS PoC), Phase 1(로컬 메모 CRUD·검색·Markdown 편집/미리보기·저장·초안 복구) 완료. Phase 2(GitHub 로그인·repo 생성/선택·동기화·자동 pull, 실사용 확인됨)와 Phase 3(자동 재시도·올리지 못한 변경 추적·git 작업 직렬화·상태 표시) 완료. Phase 4(이미지 첨부: 붙여넣기·드롭·선택, 1MiB 초과 시 JPEG 변환, assets/ 동기화) 완료. Phase 5 완료: CI 빌드 검증(macOS·Windows·Linux) 통과, `v0.1.0-rc.1` 프리릴리스 게시·파일 확인됨(2026-10-04), rc.2 불필요. 남은 것: Windows/Linux 실기기 실행 확인, 실제 스크린샷·데모 GIF, 아이콘(임시 글리프), 브라우저 로그인용 Client ID, 정식 v0.1.0. 이후 Phase는 docs/PLAN.md §8.
모바일(iOS·Android)은 [docs/MOBILE_PLAN.md](docs/MOBILE_PLAN.md): M0(git2dart PoC)·M1(뼈대)·M2(Android 실기기 로그인·저장소 연결·동기화 확인)·M3(폰 UI: + 버튼·당겨서 동기화·길게 누르기·서식 도구줄·카메라)·아이콘 완료(2026-10-05). M5 코드·CI·문서 완료 — 서명 키/Play·App Store 등록은 [docs/MOBILE_RELEASE.md](docs/MOBILE_RELEASE.md). iPhone 실기기(릴리스 빌드)에서 로그인·동기화 확인(2026-10-05; iOS 릴리스는 libgit2 심볼 제거 방지 설정이 필요했다). iPhone의 공유·사진·카메라·서식·뒤로가기, 한글 서식, 강제 종료 후 복구, 백그라운드 복귀도 사용자 확인 완료(§3-5, 단 `index.lock` 자동 정리는 미구현). **Android는 APK로 릴리스한다(2026-12-28, `release.yml`의 `build-android`, Google Play 없음), iOS는 릴리스에서 제외. APK 서명 키는 바꾸지 않는다 — 다르면 덮어 설치가 안 돼 폰 데이터가 사라진다. 남은 것: 테스트 보강, iOS 릴리스.** Android는 64비트 전용(minSdk 24), 32비트는 설치되지 않는다.
