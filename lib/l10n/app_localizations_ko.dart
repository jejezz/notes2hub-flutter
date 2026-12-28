// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get aboutTooltip => '정보';

  @override
  String aboutVersion(String version, String build) {
    return '버전 $version (빌드 $build)';
  }

  @override
  String get aboutOpenSourceLicenses => '오픈소스 라이선스';

  @override
  String get aboutRepository => 'GitHub';

  @override
  String get commonClose => '닫기';

  @override
  String aboutMenuItem(String appName) {
    return '$appName 정보';
  }

  @override
  String get themeMenuTooltip => '테마';

  @override
  String get themeSystem => '시스템 설정 따르기';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get languageMenuTooltip => '언어';

  @override
  String get languageSystem => '시스템 설정 따르기 / System';

  @override
  String get languageSystemShort => '시스템';

  @override
  String get aboutTagline => '내 Google Drive로 동기화하는 Markdown 메모 앱';

  @override
  String get aboutDescription =>
      '메모를 Markdown 파일로 저장하고, 내 Google Drive에 동기화해 여러 기기에서 이어서 씁니다. 별도 서버나 구독이 필요 없습니다.';

  @override
  String get homeEmptyTitle => '아직 메모가 없습니다';

  @override
  String get homeEmptyAction => '새 메모';

  @override
  String get notesSearchHint => '메모 검색';

  @override
  String get noteNew => '새 메모';

  @override
  String get noteUntitled => '제목 없음';

  @override
  String get notesNoResults => '검색 결과가 없습니다';

  @override
  String get noteSelectHint => '메모를 선택하거나 새로 만드세요';

  @override
  String get noteSave => '저장';

  @override
  String get noteSaved => '저장됨';

  @override
  String get noteUnsaved => '저장 안 됨';

  @override
  String get noteRevert => '변경 취소';

  @override
  String get noteDelete => '삭제';

  @override
  String get noteDeleteTitle => '메모를 삭제할까요?';

  @override
  String noteDeleteBody(String title) {
    return '\'$title\' 메모의 저장하지 않은 내용이 사라지고 휴지통으로 옮겨집니다.';
  }

  @override
  String get commonCancel => '취소';

  @override
  String get commonCopy => '복사';

  @override
  String get noteEditTab => '편집';

  @override
  String get notePreviewTab => '미리보기';

  @override
  String get noteBodyHint => '내용을 Markdown으로 입력하세요';

  @override
  String noteSaveFailed(String error) {
    return '저장하지 못했습니다: $error';
  }

  @override
  String noteLoadFailed(String error) {
    return '메모를 불러오지 못했습니다: $error';
  }

  @override
  String get syncTooltip => '동기화';

  @override
  String get syncNotConnected => 'GitHub 연결';

  @override
  String get syncRunning => '동기화 중…';

  @override
  String get syncDone => '동기화됨';

  @override
  String syncDoneAgo(String time) {
    return '동기화됨 · $time';
  }

  @override
  String syncPending(int count) {
    return '동기화 대기 $count';
  }

  @override
  String get syncOffline => '오프라인';

  @override
  String get syncError => '동기화 오류';

  @override
  String get syncReauth => '다시 로그인 필요';

  @override
  String get syncTokenUnreadable => '로그인 정보를 읽지 못함 — 다시 시도';

  @override
  String get syncRemoteAhead => '원격에 새 변경';

  @override
  String syncConflictCopies(int count) {
    return '충돌한 메모 $count개를 \"충돌\" 사본으로 보존했습니다';
  }

  @override
  String syncFailed(String error) {
    return '동기화하지 못했습니다: $error';
  }

  @override
  String get timeJustNow => '방금';

  @override
  String timeMinutesAgo(int n) {
    return '$n분 전';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n시간 전';
  }

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionAppearance => '외형';

  @override
  String get settingsMode => '모드';

  @override
  String get settingsModeSystem => '시스템';

  @override
  String get settingsPalette => '색 구성';

  @override
  String get settingsPaletteSaturn => '새턴';

  @override
  String get settingsPaletteTeal => '청록';

  @override
  String get settingsPaletteAmber => '호박';

  @override
  String get settingsPaletteRose => '장미';

  @override
  String get settingsPaletteSlate => '슬레이트';

  @override
  String get settingsPaletteHighContrast => '고대비';

  @override
  String get settingsAccount => 'GitHub 계정 (예전 방식)';

  @override
  String settingsSignedInAs(String login) {
    return '$login 님으로 로그인됨';
  }

  @override
  String get settingsSignedOut => '로그인하지 않았습니다';

  @override
  String get settingsTokenUnreadable =>
      '이 기기의 보안 저장소에서 로그인 정보를 읽지 못했습니다. 동기화 버튼을 누르면 다시 시도합니다.';

  @override
  String get settingsLoginBrowser => 'GitHub로 로그인';

  @override
  String get settingsLogout => '로그아웃';

  @override
  String get settingsRepo => '메모 저장소';

  @override
  String get settingsNoRepo => '연결된 저장소가 없습니다';

  @override
  String get settingsRepoConnect => '저장소 연결';

  @override
  String get settingsRepoChange => '변경';

  @override
  String get settingsSyncMode => '동기화 방식';

  @override
  String get settingsSyncManual => '수동';

  @override
  String get settingsSyncAuto => '자동 (30초 후)';

  @override
  String get settingsSyncHint =>
      '가져오기는 시작할 때, 창으로 돌아올 때, 5분마다 자동으로 합니다. 보내기는 위 설정을 따릅니다.';

  @override
  String get settingsSyncHintMobile =>
      '가져오기는 시작할 때, 앱으로 돌아올 때, 앱을 열어 둔 동안 5분마다 자동으로 합니다. 보내기는 위 설정을 따릅니다.';

  @override
  String get loginTitle => 'GitHub 로그인';

  @override
  String get loginTabBrowser => '브라우저';

  @override
  String get loginTabToken => '토큰';

  @override
  String get loginDeviceStep => '브라우저에서 아래 코드를 입력하고 승인하세요';

  @override
  String get loginDeviceStepMobile =>
      '코드를 복사했어요. 브라우저 열기를 누르고 입력칸을 길게 눌러 붙여넣은 뒤 승인하세요. 끝나면 이 앱으로 돌아오세요.';

  @override
  String get loginCodeCopied => '코드 복사됨';

  @override
  String get loginOpenBrowser => '브라우저 열기';

  @override
  String get loginCopyCode => '코드 복사';

  @override
  String get loginWaiting => '승인을 기다리는 중…';

  @override
  String get loginDeviceUnavailable =>
      '이 빌드에는 GitHub 앱 등록(Client ID)이 없어 브라우저 로그인을 쓸 수 없습니다. 토큰으로 로그인하세요.';

  @override
  String get loginStart => '로그인 시작';

  @override
  String get loginTokenLabel => 'Personal access token';

  @override
  String get loginTokenHelp => 'repo 권한이 있는 토큰이 필요합니다. 토큰은 OS 보안 저장소에만 저장됩니다.';

  @override
  String get loginSubmit => '로그인';

  @override
  String loginFailed(String error) {
    return '로그인하지 못했습니다: $error';
  }

  @override
  String get repoTitle => '메모 저장소 연결';

  @override
  String get repoCreateTitle => '새 비공개 저장소 만들기';

  @override
  String get repoNameLabel => '저장소 이름';

  @override
  String get repoCreate => '만들기';

  @override
  String get repoExisting => '기존 저장소에서 선택';

  @override
  String get repoSearch => '저장소 검색';

  @override
  String get repoPublic => '공개';

  @override
  String get repoPrivate => '비공개';

  @override
  String get repoPublicConfirmTitle => '공개 저장소입니다';

  @override
  String repoPublicConfirmBody(String name) {
    return '\'$name\'은(는) 누구나 볼 수 있는 공개 저장소입니다. 메모가 모두에게 공개됩니다. 그래도 연결할까요?';
  }

  @override
  String get repoConnect => '연결';

  @override
  String repoAutoConnected(String name) {
    return '$name에 연결했어요';
  }

  @override
  String get repoConnecting => '연결 중…';

  @override
  String get repoNoMatch => '일치하는 저장소가 없습니다';

  @override
  String repoLoadFailed(String error) {
    return '저장소 목록을 불러오지 못했습니다: $error';
  }

  @override
  String repoConnectFailed(String error) {
    return '저장소를 연결하지 못했습니다: $error';
  }

  @override
  String get settingsTooltip => '설정';

  @override
  String syncUnsavedSkipped(int count) {
    return '저장하지 않은 메모 $count개는 동기화에 포함되지 않았습니다';
  }

  @override
  String get syncUnpushed => '올리지 못한 변경';

  @override
  String get imageAdd => '이미지 추가';

  @override
  String get imageProcessing => '이미지를 넣는 중…';

  @override
  String imageProcessingCount(int done, int total) {
    return '이미지를 넣는 중… $done / $total';
  }

  @override
  String get imageProcessingHint => '큰 사진은 1MB 미만으로 줄이느라 시간이 조금 걸립니다.';

  @override
  String get shareTooltip => '공유';

  @override
  String get shareTitle => '메모 공유';

  @override
  String get shareFull => '전체 공유';

  @override
  String get shareFullHint => '메일 등 — 글 전체와 이미지를 모두. 카카오톡 같은 일부 메신저는 이미지만 전달해요';

  @override
  String get shareTextOnly => '글만 공유';

  @override
  String get shareTextOnlyHint => '카카오톡 등 메신저 — 이미지 없이 글 전체';

  @override
  String get shareSms => '문자용';

  @override
  String shareSmsHint(int max) {
    return '앞 $max자까지, 이미지는 첫 번째 1장만';
  }

  @override
  String get shareCopy => '텍스트 복사';

  @override
  String get shareCopyHint => '글만 클립보드에 복사 (이미지 제외)';

  @override
  String get shareCopied => '클립보드에 복사했어요';

  @override
  String shareFailed(String error) {
    return '공유하지 못했습니다: $error';
  }

  @override
  String get shareNothing => '아직 공유할 내용이 없어요';

  @override
  String get imageDropHere => '이미지를 놓아서 추가';

  @override
  String get imageBroken => '이미지를 찾을 수 없습니다';

  @override
  String imageConverted(String name, String before, String after) {
    return '$name: 1MB를 넘어 JPEG로 줄였습니다 ($before → $after)';
  }

  @override
  String imageStillLarge(String name, String size) {
    return '$name: 최대한 줄였지만 여전히 1MB가 넘습니다 ($size)';
  }

  @override
  String imageAnimatedTooLarge(String name) {
    return '$name: 움직이는 이미지는 줄일 수 없어서 1MB를 넘는 파일은 추가하지 못했습니다';
  }

  @override
  String imageUnsupported(String name) {
    return '$name: 지원하지 않거나 읽을 수 없는 이미지입니다';
  }

  @override
  String imageFailed(String name, String error) {
    return '$name: 이미지를 추가하지 못했습니다: $error';
  }

  @override
  String get boardCaptureSend => '빠른 메모 저장';

  @override
  String get formatBold => '굵게';

  @override
  String get formatItalic => '기울임';

  @override
  String get formatHeading => '제목';

  @override
  String get formatList => '목록';

  @override
  String get formatChecklist => '체크리스트';

  @override
  String get formatQuote => '인용';

  @override
  String get formatLink => '링크';

  @override
  String get imageTakePhoto => '사진 찍기';

  @override
  String get imageFromGallery => '사진 보관함';

  @override
  String get boardCaptureHint => '생각나는 대로 쓰고 Enter를 누르세요';

  @override
  String get boardToday => '오늘';

  @override
  String get boardYesterday => '어제';

  @override
  String get boardThisWeek => '이번 주';

  @override
  String get boardEarlier => '이전';

  @override
  String get boardBookmarks => '북마크';

  @override
  String get noteBookmarkAdd => '북마크';

  @override
  String get noteBookmarkRemove => '북마크 해제';

  @override
  String get chipSynced => '동기화됨';

  @override
  String get chipPending => '동기화 대기';

  @override
  String get chipConflict => '충돌 사본';

  @override
  String get editorBack => '보드로 돌아가기';

  @override
  String get boardEmptyHint => '위 입력창에 바로 쓰거나 새 메모를 만드세요.';

  @override
  String get loginAdvancedToken => '토큰으로 로그인 (고급)';

  @override
  String get loginBrowserFirst =>
      '브라우저에서 GitHub 계정으로 승인하면 끝납니다. 토큰을 만들거나 보관할 필요가 없습니다.';

  @override
  String get loginRetry => '다시 시도';

  @override
  String get repoSuggested => 'Notes2Hub 저장소';

  @override
  String get repoSuggestedHint =>
      '이 계정에서 Notes2Hub가 쓰던 저장소입니다. 다른 PC에서 쓰던 메모를 이어서 쓰려면 연결하세요.';

  @override
  String get repoUseThis => '이 저장소로 연결';

  @override
  String get windowTooltip => '창 배치';

  @override
  String get windowDockLeft => '화면 왼쪽에 붙이기';

  @override
  String get windowDockRight => '화면 오른쪽에 붙이기';

  @override
  String get windowUndock => '원래 크기로';

  @override
  String get moreTooltip => '더 보기';

  @override
  String get settingsWindow => '창';

  @override
  String get settingsWindowDock => '화면에 붙이기';

  @override
  String get settingsDockNone => '안 붙임';

  @override
  String get settingsDockLeft => '왼쪽';

  @override
  String get settingsDockRight => '오른쪽';

  @override
  String get settingsAutoExpand => '편집할 때 창을 자동으로 넓히기';

  @override
  String get settingsAutoExpandHint =>
      '창이 화면 가장자리에 붙어 있으면, 메모를 열 때 폭을 넓히고 보드로 돌아오면 원래대로 되돌립니다.';

  @override
  String noteMovedToTrash(String title) {
    return '\'$title\' 메모를 휴지통으로 옮겼습니다';
  }

  @override
  String get commonUndo => '되돌리기';

  @override
  String get trashTooltip => '휴지통';

  @override
  String get trashEmpty => '휴지통이 비어 있습니다';

  @override
  String get trashHint => '휴지통의 메모는 30일이 지나면 완전히 삭제됩니다.';

  @override
  String get trashRestore => '복원';

  @override
  String get trashPurge => '완전히 삭제';

  @override
  String trashPurgeConfirm(String title) {
    return '\'$title\' 메모를 완전히 삭제할까요? 되돌릴 수 없습니다.';
  }

  @override
  String get trashEmptyAll => '휴지통 비우기';

  @override
  String trashEmptyAllConfirm(int count) {
    return '휴지통의 메모 $count개를 모두 완전히 삭제할까요? 되돌릴 수 없습니다.';
  }

  @override
  String trashDeletedAt(String date) {
    return '$date에 삭제';
  }

  @override
  String get historyTooltip => '버전 기록';

  @override
  String get historyTitle => '버전 기록';

  @override
  String get historyHint => '동기화할 때마다 그 시점의 내용이 기록됩니다. 저장만 한 변경은 아직 없습니다.';

  @override
  String get historyEmpty => '아직 기록이 없습니다. 동기화하면 이 메모의 버전이 쌓입니다.';

  @override
  String historyLoadFailed(String error) {
    return '버전 기록을 불러오지 못했습니다: $error';
  }

  @override
  String get historyRestore => '이 버전으로 되돌리기';

  @override
  String get historyRestored => '이전 버전을 편집기에 불러왔습니다. 저장하면 반영됩니다.';

  @override
  String get historyNoSuchVersion => '그 버전의 내용을 찾지 못했습니다.';

  @override
  String get formatStrike => '취소선';

  @override
  String get formatCode => '인라인 코드';

  @override
  String get formatCodeBlock => '코드 블록';

  @override
  String get formatNumbered => '번호 목록';

  @override
  String get formatTable => '표';

  @override
  String get formatRule => '구분선';

  @override
  String get formatTidy => 'Markdown 정리 (붙여넣은 글의 줄바꿈·목록 정돈)';

  @override
  String get formatNoteLink => '메모 링크';

  @override
  String get noteLinkPickerTitle => '링크할 메모';

  @override
  String get noteLinkSearchHint => '제목 검색';

  @override
  String get noteLinkNone => '링크할 메모가 없습니다';

  @override
  String get backlinksLabel => '이 메모를 가리키는 메모';

  @override
  String linksFixed(int count) {
    return '제목이 바뀌어 $count개 메모의 링크를 고쳤습니다';
  }

  @override
  String get quickCaptureTitle => '빠른 메모';

  @override
  String get quickCaptureHint => 'Enter로 저장, Shift+Enter로 줄바꿈';

  @override
  String settingsQuickCapture(String keys) {
    return '빠른 메모 단축키 ($keys)';
  }

  @override
  String get settingsQuickCaptureHint =>
      '다른 앱을 쓰는 중에도 눌러서 메모를 바로 적습니다. 앱이 실행 중일 때만 동작합니다.';

  @override
  String get settingsQuickCaptureTaken => '다른 앱이 이미 이 단축키를 쓰고 있어 등록하지 못했습니다.';

  @override
  String get settingsKeepRunning => '창을 닫아도 백그라운드에서 계속 실행';

  @override
  String get settingsKeepRunningHint =>
      '창의 닫기 버튼은 창만 숨기고, 단축키는 계속 동작합니다. 앱을 끝내려면 ⌘Q를 누르세요. Dock 아이콘을 누르면 창이 다시 열립니다.';

  @override
  String get updateCheckMenuItem => '업데이트 확인';

  @override
  String get updateChecking => '업데이트를 확인하는 중…';

  @override
  String get updateAvailableTitle => '새 버전이 있습니다';

  @override
  String updateAvailableBody(String appName, String current, String latest) {
    return '$appName $latest 버전이 나왔습니다. (현재 $current)';
  }

  @override
  String get updateReleaseNotes => '변경 내용';

  @override
  String updateMoreChanges(int count) {
    return '외 $count건';
  }

  @override
  String get updateViewReleaseNotes => '릴리스 노트 보기';

  @override
  String get updateNow => '지금 업데이트';

  @override
  String get updateLater => '나중에';

  @override
  String get updateSkipVersion => '이 버전 건너뛰기';

  @override
  String get updateDownloading => '내려받는 중…';

  @override
  String get updateVerifying => '파일을 확인하는 중…';

  @override
  String updateDownloadProgress(String received, String total) {
    return '$received / $total';
  }

  @override
  String get updateCancel => '취소';

  @override
  String get updateFailedTitle => '업데이트하지 못했습니다';

  @override
  String get updateCheckFailedTitle => '업데이트를 확인하지 못했습니다';

  @override
  String get updateErrorNetwork =>
      '업데이트 서버에 연결하지 못했습니다. 인터넷 연결을 확인한 뒤 다시 시도해 주세요.';

  @override
  String get updateErrorChecksum =>
      '내려받은 파일이 올바르지 않아 설치하지 않았습니다. 잠시 뒤에 다시 시도해 주세요.';

  @override
  String get updateErrorInstall => '설치를 시작하지 못했습니다.';

  @override
  String get updateErrorGeneric =>
      '업데이트 서버에서 예상하지 못한 응답을 받았습니다. 잠시 뒤에 다시 시도해 주세요.';

  @override
  String get updateUpToDateTitle => '최신 버전입니다';

  @override
  String updateUpToDateBody(String version) {
    return '$version 버전을 사용 중입니다.';
  }

  @override
  String get updateUnavailableTitle => '직접 설치해 주세요';

  @override
  String updateUnavailableBody(String latest) {
    return '$latest 버전이 있지만 앱에서 자동으로 설치할 수 없습니다. 릴리스 페이지에서 받아 주세요.';
  }

  @override
  String get updateOpenReleasePage => '릴리스 페이지 열기';

  @override
  String get updateBrowserDownloadTitle => '브라우저에서 내려받습니다';

  @override
  String updateBrowserDownloadBody(String appName) {
    return '브라우저가 새 버전 내려받기를 시작합니다. 받은 DMG를 열어 $appName 을(를) Applications 폴더로 끌어다 놓아 주세요. 실행 중이면 종료한 뒤 덮어쓰세요.';
  }

  @override
  String get updateMacosOpenedTitle => '설치 창이 열렸습니다';

  @override
  String updateMacosOpenedBody(String appName) {
    return '열린 창에서 $appName 을(를) Applications 폴더로 끌어다 놓아 주세요. 실행 중이면 종료한 뒤 덮어쓰세요.';
  }

  @override
  String get updateAndroidOpenedTitle => '설치 화면을 열었습니다';

  @override
  String updateAndroidOpenedBody(String appName) {
    return '설치 화면에서 업데이트를 눌러 주세요. 설치하는 동안 $appName 이(가) 종료됩니다.';
  }

  @override
  String get updateAndroidPermissionTitle => '설치 허용이 필요합니다';

  @override
  String updateAndroidPermissionBody(String appName) {
    return '열린 설정 화면에서 $appName 의 앱 설치를 허용한 뒤, 돌아와서 계속을 눌러 주세요.';
  }

  @override
  String get updateContinueInstall => '계속';

  @override
  String get updateWindowsInstallTitle => '설치 프로그램을 열었습니다';

  @override
  String updateWindowsInstallBody(String appName) {
    return '설치하려면 $appName 을(를) 종료해야 합니다. 설치 프로그램의 안내를 따라 주세요.';
  }

  @override
  String updateQuitApp(String appName) {
    return '$appName 종료';
  }

  @override
  String get updateLinuxInstallTitle => '설치를 준비했습니다';

  @override
  String updateLinuxInstallBody(String appName) {
    return '$appName 을(를) 종료하고 설치합니다. 설치가 끝나면 자동으로 다시 시작됩니다.';
  }

  @override
  String get updateQuitAndInstall => '종료하고 설치';

  @override
  String get reminderTitle => '알람';

  @override
  String get reminderTooltip => '알람';

  @override
  String get reminderSet => '알람 설정';

  @override
  String get reminderClear => '알람 끄기';

  @override
  String get reminderPast => '지난 시각에는 알람을 맞출 수 없어요';

  @override
  String get reminderDone => '확인';

  @override
  String get reminderSnooze => '10분 뒤';

  @override
  String get reminderOpen => '메모 열기';

  @override
  String get syncNotConnectedDrive => 'Google Drive 연결';

  @override
  String get syncMoved => 'Google Drive로 옮겨야 함';

  @override
  String get syncMovedDetail =>
      '다른 기기에서 메모를 Google Drive로 옮겼습니다. 눌러서 이 기기도 옮기세요.';

  @override
  String get syncUpdateRequired => '앱 업데이트 필요';

  @override
  String syncUpdateRequiredDetail(String version) {
    return '동기화 데이터가 Notes2Hub $version에서 만든 새 형식입니다. 메모를 보호하려고 동기화를 멈췄습니다. 앱을 업데이트하세요.';
  }

  @override
  String get settingsDrive => 'Google Drive';

  @override
  String get settingsDriveLogin => 'Google 계정으로 로그인';

  @override
  String get settingsDriveMigrate => 'Google Drive로 옮기기';

  @override
  String get settingsDriveMigrateHint =>
      '지금은 GitHub 저장소로 동기화합니다. Google Drive로 옮기면 로그인만으로 모든 기기에서 이어서 쓸 수 있습니다.';

  @override
  String settingsDriveSignedIn(String email) {
    return '$email 계정의 Google Drive로 동기화합니다';
  }

  @override
  String get settingsDriveSignedOut =>
      '로그인하면 Google Drive의 Notes2Hub 폴더로 메모를 동기화합니다';

  @override
  String get driveUnavailable =>
      '이 빌드에는 Google 로그인 설정이 없어 Google Drive를 쓸 수 없습니다.';

  @override
  String get driveConnectTitle => 'Google Drive 연결';

  @override
  String get driveSignInHint => '브라우저에서 Google 계정을 고르고 승인하세요. 끝나면 자동으로 이어집니다.';

  @override
  String get driveScopeHint =>
      'Notes2Hub는 자기가 만든 파일만 볼 수 있고, Drive의 다른 파일은 볼 수 없습니다.';

  @override
  String get driveSignInDonePage => '로그인했습니다. 이 창을 닫고 Notes2Hub로 돌아가세요.';

  @override
  String get driveReopenBrowser => '브라우저 다시 열기';

  @override
  String get driveMigrateTitle => 'Google Drive로 옮기기';

  @override
  String get driveMigrateBody =>
      'GitHub 저장소의 메모와 이미지를 모두 Google Drive로 옮깁니다. 이 기기의 메모와 GitHub의 기록은 지워지지 않습니다.\n\n옮긴 뒤에는 GitHub로 동기화하지 않습니다. 다른 기기에서는 앱을 업데이트하고 같은 Google 계정으로 로그인하면 됩니다.';

  @override
  String driveMigrateRequiredBody(String device, String account) {
    return '다른 기기($device)에서 메모를 Google Drive로 옮겼습니다. GitHub 동기화는 멈췄습니다.\n\n같은 Google 계정($account)으로 로그인하면 이 기기에만 있던 변경까지 합쳐서 이어서 쓸 수 있습니다.';
  }

  @override
  String get driveArchive => 'GitHub 저장소를 읽기 전용(보관)으로 바꾸기';

  @override
  String get driveArchiveHint =>
      '업데이트하지 않은 기기가 GitHub에 계속 올리지 못하게 막습니다. GitHub 설정에서 언제든 되돌릴 수 있습니다. 저장소를 다른 용도로도 쓴다면 끄세요.';

  @override
  String get driveMigrateStart => '로그인하고 옮기기';

  @override
  String get driveLater => '나중에';

  @override
  String get driveStepGitHub => 'GitHub에서 최신 메모를 가져오는 중…';

  @override
  String get driveStepUpload => 'Google Drive와 맞추는 중…';

  @override
  String driveStepUploadCount(int done, int total) {
    return 'Google Drive와 맞추는 중… $done/$total';
  }

  @override
  String get driveStepMark => 'GitHub에 이전 표시를 남기는 중…';

  @override
  String get driveMigrated => '메모를 Google Drive로 옮겼습니다';

  @override
  String driveFailed(String error) {
    return '완료하지 못했습니다: $error\n메모는 그대로 있습니다. 다시 시도하면 이어서 합니다.';
  }

  @override
  String get driveNeedsGitHub =>
      '옮기기 전에 GitHub의 최신 메모를 받아야 하는데 GitHub 로그인이 만료됐습니다.';

  @override
  String driveWrongAccount(String account) {
    return '다른 기기가 옮긴 메모가 이 Google 계정에 없습니다. $account 계정으로 로그인하세요.';
  }

  @override
  String get driveOtherAccount => '다른 계정으로 로그인';

  @override
  String get driveUseThisAccount => '이 계정으로 계속';

  @override
  String driveHandoffPending(String error) {
    return '메모는 Google Drive로 옮겼지만 GitHub에 이전 표시를 아직 남기지 못해 다른 기기가 알 수 없습니다. 자동으로 다시 시도합니다. $error';
  }

  @override
  String get driveHandoffSkip => '표시하지 않고 GitHub 연결 해제';
}
