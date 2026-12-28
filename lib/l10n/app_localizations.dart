import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @aboutTooltip.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get aboutTooltip;

  /// No description provided for @aboutVersion.
  ///
  /// In ko, this message translates to:
  /// **'버전 {version} (빌드 {build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @aboutRepository.
  ///
  /// In ko, this message translates to:
  /// **'GitHub'**
  String get aboutRepository;

  /// No description provided for @commonClose.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get commonClose;

  /// No description provided for @aboutMenuItem.
  ///
  /// In ko, this message translates to:
  /// **'{appName} 정보'**
  String aboutMenuItem(String appName);

  /// No description provided for @themeMenuTooltip.
  ///
  /// In ko, this message translates to:
  /// **'테마'**
  String get themeMenuTooltip;

  /// No description provided for @themeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정 따르기'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ko, this message translates to:
  /// **'라이트'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ko, this message translates to:
  /// **'다크'**
  String get themeDark;

  /// No description provided for @languageMenuTooltip.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get languageMenuTooltip;

  /// No description provided for @languageSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정 따르기 / System'**
  String get languageSystem;

  /// No description provided for @languageSystemShort.
  ///
  /// In ko, this message translates to:
  /// **'시스템'**
  String get languageSystemShort;

  /// No description provided for @aboutTagline.
  ///
  /// In ko, this message translates to:
  /// **'내 Google Drive로 동기화하는 Markdown 메모 앱'**
  String get aboutTagline;

  /// No description provided for @aboutDescription.
  ///
  /// In ko, this message translates to:
  /// **'메모를 Markdown 파일로 저장하고, 내 Google Drive에 동기화해 여러 기기에서 이어서 씁니다. 별도 서버나 구독이 필요 없습니다.'**
  String get aboutDescription;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 메모가 없습니다'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyAction.
  ///
  /// In ko, this message translates to:
  /// **'새 메모'**
  String get homeEmptyAction;

  /// No description provided for @notesSearchHint.
  ///
  /// In ko, this message translates to:
  /// **'메모 검색'**
  String get notesSearchHint;

  /// No description provided for @noteNew.
  ///
  /// In ko, this message translates to:
  /// **'새 메모'**
  String get noteNew;

  /// No description provided for @noteUntitled.
  ///
  /// In ko, this message translates to:
  /// **'제목 없음'**
  String get noteUntitled;

  /// No description provided for @notesNoResults.
  ///
  /// In ko, this message translates to:
  /// **'검색 결과가 없습니다'**
  String get notesNoResults;

  /// No description provided for @noteSelectHint.
  ///
  /// In ko, this message translates to:
  /// **'메모를 선택하거나 새로 만드세요'**
  String get noteSelectHint;

  /// No description provided for @noteSave.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get noteSave;

  /// No description provided for @noteSaved.
  ///
  /// In ko, this message translates to:
  /// **'저장됨'**
  String get noteSaved;

  /// No description provided for @noteUnsaved.
  ///
  /// In ko, this message translates to:
  /// **'저장 안 됨'**
  String get noteUnsaved;

  /// No description provided for @noteRevert.
  ///
  /// In ko, this message translates to:
  /// **'변경 취소'**
  String get noteRevert;

  /// No description provided for @noteDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get noteDelete;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'메모를 삭제할까요?'**
  String get noteDeleteTitle;

  /// No description provided for @noteDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'\'{title}\' 메모의 저장하지 않은 내용이 사라지고 휴지통으로 옮겨집니다.'**
  String noteDeleteBody(String title);

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @commonCopy.
  ///
  /// In ko, this message translates to:
  /// **'복사'**
  String get commonCopy;

  /// No description provided for @noteEditTab.
  ///
  /// In ko, this message translates to:
  /// **'편집'**
  String get noteEditTab;

  /// No description provided for @notePreviewTab.
  ///
  /// In ko, this message translates to:
  /// **'미리보기'**
  String get notePreviewTab;

  /// No description provided for @noteBodyHint.
  ///
  /// In ko, this message translates to:
  /// **'내용을 Markdown으로 입력하세요'**
  String get noteBodyHint;

  /// No description provided for @noteSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했습니다: {error}'**
  String noteSaveFailed(String error);

  /// No description provided for @noteLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'메모를 불러오지 못했습니다: {error}'**
  String noteLoadFailed(String error);

  /// No description provided for @syncTooltip.
  ///
  /// In ko, this message translates to:
  /// **'동기화'**
  String get syncTooltip;

  /// No description provided for @syncNotConnected.
  ///
  /// In ko, this message translates to:
  /// **'GitHub 연결'**
  String get syncNotConnected;

  /// No description provided for @syncRunning.
  ///
  /// In ko, this message translates to:
  /// **'동기화 중…'**
  String get syncRunning;

  /// No description provided for @syncDone.
  ///
  /// In ko, this message translates to:
  /// **'동기화됨'**
  String get syncDone;

  /// No description provided for @syncDoneAgo.
  ///
  /// In ko, this message translates to:
  /// **'동기화됨 · {time}'**
  String syncDoneAgo(String time);

  /// No description provided for @syncPending.
  ///
  /// In ko, this message translates to:
  /// **'동기화 대기 {count}'**
  String syncPending(int count);

  /// No description provided for @syncOffline.
  ///
  /// In ko, this message translates to:
  /// **'오프라인'**
  String get syncOffline;

  /// No description provided for @syncError.
  ///
  /// In ko, this message translates to:
  /// **'동기화 오류'**
  String get syncError;

  /// No description provided for @syncReauth.
  ///
  /// In ko, this message translates to:
  /// **'다시 로그인 필요'**
  String get syncReauth;

  /// No description provided for @syncTokenUnreadable.
  ///
  /// In ko, this message translates to:
  /// **'로그인 정보를 읽지 못함 — 다시 시도'**
  String get syncTokenUnreadable;

  /// No description provided for @syncRemoteAhead.
  ///
  /// In ko, this message translates to:
  /// **'원격에 새 변경'**
  String get syncRemoteAhead;

  /// No description provided for @syncConflictCopies.
  ///
  /// In ko, this message translates to:
  /// **'충돌한 메모 {count}개를 \"충돌\" 사본으로 보존했습니다'**
  String syncConflictCopies(int count);

  /// No description provided for @syncFailed.
  ///
  /// In ko, this message translates to:
  /// **'동기화하지 못했습니다: {error}'**
  String syncFailed(String error);

  /// No description provided for @timeJustNow.
  ///
  /// In ko, this message translates to:
  /// **'방금'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In ko, this message translates to:
  /// **'{n}분 전'**
  String timeMinutesAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In ko, this message translates to:
  /// **'{n}시간 전'**
  String timeHoursAgo(int n);

  /// No description provided for @settingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In ko, this message translates to:
  /// **'외형'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsMode.
  ///
  /// In ko, this message translates to:
  /// **'모드'**
  String get settingsMode;

  /// No description provided for @settingsModeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템'**
  String get settingsModeSystem;

  /// No description provided for @settingsPalette.
  ///
  /// In ko, this message translates to:
  /// **'색 구성'**
  String get settingsPalette;

  /// No description provided for @settingsPaletteSaturn.
  ///
  /// In ko, this message translates to:
  /// **'새턴'**
  String get settingsPaletteSaturn;

  /// No description provided for @settingsPaletteTeal.
  ///
  /// In ko, this message translates to:
  /// **'청록'**
  String get settingsPaletteTeal;

  /// No description provided for @settingsPaletteAmber.
  ///
  /// In ko, this message translates to:
  /// **'호박'**
  String get settingsPaletteAmber;

  /// No description provided for @settingsPaletteRose.
  ///
  /// In ko, this message translates to:
  /// **'장미'**
  String get settingsPaletteRose;

  /// No description provided for @settingsPaletteSlate.
  ///
  /// In ko, this message translates to:
  /// **'슬레이트'**
  String get settingsPaletteSlate;

  /// No description provided for @settingsPaletteHighContrast.
  ///
  /// In ko, this message translates to:
  /// **'고대비'**
  String get settingsPaletteHighContrast;

  /// No description provided for @settingsAccount.
  ///
  /// In ko, this message translates to:
  /// **'GitHub 계정 (예전 방식)'**
  String get settingsAccount;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In ko, this message translates to:
  /// **'{login} 님으로 로그인됨'**
  String settingsSignedInAs(String login);

  /// No description provided for @settingsSignedOut.
  ///
  /// In ko, this message translates to:
  /// **'로그인하지 않았습니다'**
  String get settingsSignedOut;

  /// No description provided for @settingsTokenUnreadable.
  ///
  /// In ko, this message translates to:
  /// **'이 기기의 보안 저장소에서 로그인 정보를 읽지 못했습니다. 동기화 버튼을 누르면 다시 시도합니다.'**
  String get settingsTokenUnreadable;

  /// No description provided for @settingsLoginBrowser.
  ///
  /// In ko, this message translates to:
  /// **'GitHub로 로그인'**
  String get settingsLoginBrowser;

  /// No description provided for @settingsLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get settingsLogout;

  /// No description provided for @settingsRepo.
  ///
  /// In ko, this message translates to:
  /// **'메모 저장소'**
  String get settingsRepo;

  /// No description provided for @settingsNoRepo.
  ///
  /// In ko, this message translates to:
  /// **'연결된 저장소가 없습니다'**
  String get settingsNoRepo;

  /// No description provided for @settingsRepoConnect.
  ///
  /// In ko, this message translates to:
  /// **'저장소 연결'**
  String get settingsRepoConnect;

  /// No description provided for @settingsRepoChange.
  ///
  /// In ko, this message translates to:
  /// **'변경'**
  String get settingsRepoChange;

  /// No description provided for @settingsSyncMode.
  ///
  /// In ko, this message translates to:
  /// **'동기화 방식'**
  String get settingsSyncMode;

  /// No description provided for @settingsSyncManual.
  ///
  /// In ko, this message translates to:
  /// **'수동'**
  String get settingsSyncManual;

  /// No description provided for @settingsSyncAuto.
  ///
  /// In ko, this message translates to:
  /// **'자동 (30초 후)'**
  String get settingsSyncAuto;

  /// No description provided for @settingsSyncHint.
  ///
  /// In ko, this message translates to:
  /// **'가져오기는 시작할 때, 창으로 돌아올 때, 5분마다 자동으로 합니다. 보내기는 위 설정을 따릅니다.'**
  String get settingsSyncHint;

  /// No description provided for @settingsSyncHintMobile.
  ///
  /// In ko, this message translates to:
  /// **'가져오기는 시작할 때, 앱으로 돌아올 때, 앱을 열어 둔 동안 5분마다 자동으로 합니다. 보내기는 위 설정을 따릅니다.'**
  String get settingsSyncHintMobile;

  /// No description provided for @loginTitle.
  ///
  /// In ko, this message translates to:
  /// **'GitHub 로그인'**
  String get loginTitle;

  /// No description provided for @loginTabBrowser.
  ///
  /// In ko, this message translates to:
  /// **'브라우저'**
  String get loginTabBrowser;

  /// No description provided for @loginTabToken.
  ///
  /// In ko, this message translates to:
  /// **'토큰'**
  String get loginTabToken;

  /// No description provided for @loginDeviceStep.
  ///
  /// In ko, this message translates to:
  /// **'브라우저에서 아래 코드를 입력하고 승인하세요'**
  String get loginDeviceStep;

  /// No description provided for @loginDeviceStepMobile.
  ///
  /// In ko, this message translates to:
  /// **'코드를 복사했어요. 브라우저 열기를 누르고 입력칸을 길게 눌러 붙여넣은 뒤 승인하세요. 끝나면 이 앱으로 돌아오세요.'**
  String get loginDeviceStepMobile;

  /// No description provided for @loginCodeCopied.
  ///
  /// In ko, this message translates to:
  /// **'코드 복사됨'**
  String get loginCodeCopied;

  /// No description provided for @loginOpenBrowser.
  ///
  /// In ko, this message translates to:
  /// **'브라우저 열기'**
  String get loginOpenBrowser;

  /// No description provided for @loginCopyCode.
  ///
  /// In ko, this message translates to:
  /// **'코드 복사'**
  String get loginCopyCode;

  /// No description provided for @loginWaiting.
  ///
  /// In ko, this message translates to:
  /// **'승인을 기다리는 중…'**
  String get loginWaiting;

  /// No description provided for @loginDeviceUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'이 빌드에는 GitHub 앱 등록(Client ID)이 없어 브라우저 로그인을 쓸 수 없습니다. 토큰으로 로그인하세요.'**
  String get loginDeviceUnavailable;

  /// No description provided for @loginStart.
  ///
  /// In ko, this message translates to:
  /// **'로그인 시작'**
  String get loginStart;

  /// No description provided for @loginTokenLabel.
  ///
  /// In ko, this message translates to:
  /// **'Personal access token'**
  String get loginTokenLabel;

  /// No description provided for @loginTokenHelp.
  ///
  /// In ko, this message translates to:
  /// **'repo 권한이 있는 토큰이 필요합니다. 토큰은 OS 보안 저장소에만 저장됩니다.'**
  String get loginTokenHelp;

  /// No description provided for @loginSubmit.
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get loginSubmit;

  /// No description provided for @loginFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인하지 못했습니다: {error}'**
  String loginFailed(String error);

  /// No description provided for @repoTitle.
  ///
  /// In ko, this message translates to:
  /// **'메모 저장소 연결'**
  String get repoTitle;

  /// No description provided for @repoCreateTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 비공개 저장소 만들기'**
  String get repoCreateTitle;

  /// No description provided for @repoNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'저장소 이름'**
  String get repoNameLabel;

  /// No description provided for @repoCreate.
  ///
  /// In ko, this message translates to:
  /// **'만들기'**
  String get repoCreate;

  /// No description provided for @repoExisting.
  ///
  /// In ko, this message translates to:
  /// **'기존 저장소에서 선택'**
  String get repoExisting;

  /// No description provided for @repoSearch.
  ///
  /// In ko, this message translates to:
  /// **'저장소 검색'**
  String get repoSearch;

  /// No description provided for @repoPublic.
  ///
  /// In ko, this message translates to:
  /// **'공개'**
  String get repoPublic;

  /// No description provided for @repoPrivate.
  ///
  /// In ko, this message translates to:
  /// **'비공개'**
  String get repoPrivate;

  /// No description provided for @repoPublicConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'공개 저장소입니다'**
  String get repoPublicConfirmTitle;

  /// No description provided for @repoPublicConfirmBody.
  ///
  /// In ko, this message translates to:
  /// **'\'{name}\'은(는) 누구나 볼 수 있는 공개 저장소입니다. 메모가 모두에게 공개됩니다. 그래도 연결할까요?'**
  String repoPublicConfirmBody(String name);

  /// No description provided for @repoConnect.
  ///
  /// In ko, this message translates to:
  /// **'연결'**
  String get repoConnect;

  /// No description provided for @repoAutoConnected.
  ///
  /// In ko, this message translates to:
  /// **'{name}에 연결했어요'**
  String repoAutoConnected(String name);

  /// No description provided for @repoConnecting.
  ///
  /// In ko, this message translates to:
  /// **'연결 중…'**
  String get repoConnecting;

  /// No description provided for @repoNoMatch.
  ///
  /// In ko, this message translates to:
  /// **'일치하는 저장소가 없습니다'**
  String get repoNoMatch;

  /// No description provided for @repoLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장소 목록을 불러오지 못했습니다: {error}'**
  String repoLoadFailed(String error);

  /// No description provided for @repoConnectFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장소를 연결하지 못했습니다: {error}'**
  String repoConnectFailed(String error);

  /// No description provided for @settingsTooltip.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTooltip;

  /// No description provided for @syncUnsavedSkipped.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 않은 메모 {count}개는 동기화에 포함되지 않았습니다'**
  String syncUnsavedSkipped(int count);

  /// No description provided for @syncUnpushed.
  ///
  /// In ko, this message translates to:
  /// **'올리지 못한 변경'**
  String get syncUnpushed;

  /// No description provided for @imageAdd.
  ///
  /// In ko, this message translates to:
  /// **'이미지 추가'**
  String get imageAdd;

  /// No description provided for @imageProcessing.
  ///
  /// In ko, this message translates to:
  /// **'이미지를 넣는 중…'**
  String get imageProcessing;

  /// No description provided for @imageProcessingCount.
  ///
  /// In ko, this message translates to:
  /// **'이미지를 넣는 중… {done} / {total}'**
  String imageProcessingCount(int done, int total);

  /// No description provided for @imageProcessingHint.
  ///
  /// In ko, this message translates to:
  /// **'큰 사진은 1MB 미만으로 줄이느라 시간이 조금 걸립니다.'**
  String get imageProcessingHint;

  /// No description provided for @shareTooltip.
  ///
  /// In ko, this message translates to:
  /// **'공유'**
  String get shareTooltip;

  /// No description provided for @shareTitle.
  ///
  /// In ko, this message translates to:
  /// **'메모 공유'**
  String get shareTitle;

  /// No description provided for @shareFull.
  ///
  /// In ko, this message translates to:
  /// **'전체 공유'**
  String get shareFull;

  /// No description provided for @shareFullHint.
  ///
  /// In ko, this message translates to:
  /// **'메일 등 — 글 전체와 이미지를 모두. 카카오톡 같은 일부 메신저는 이미지만 전달해요'**
  String get shareFullHint;

  /// No description provided for @shareTextOnly.
  ///
  /// In ko, this message translates to:
  /// **'글만 공유'**
  String get shareTextOnly;

  /// No description provided for @shareTextOnlyHint.
  ///
  /// In ko, this message translates to:
  /// **'카카오톡 등 메신저 — 이미지 없이 글 전체'**
  String get shareTextOnlyHint;

  /// No description provided for @shareSms.
  ///
  /// In ko, this message translates to:
  /// **'문자용'**
  String get shareSms;

  /// No description provided for @shareSmsHint.
  ///
  /// In ko, this message translates to:
  /// **'앞 {max}자까지, 이미지는 첫 번째 1장만'**
  String shareSmsHint(int max);

  /// No description provided for @shareCopy.
  ///
  /// In ko, this message translates to:
  /// **'텍스트 복사'**
  String get shareCopy;

  /// No description provided for @shareCopyHint.
  ///
  /// In ko, this message translates to:
  /// **'글만 클립보드에 복사 (이미지 제외)'**
  String get shareCopyHint;

  /// No description provided for @shareCopied.
  ///
  /// In ko, this message translates to:
  /// **'클립보드에 복사했어요'**
  String get shareCopied;

  /// No description provided for @shareFailed.
  ///
  /// In ko, this message translates to:
  /// **'공유하지 못했습니다: {error}'**
  String shareFailed(String error);

  /// No description provided for @shareNothing.
  ///
  /// In ko, this message translates to:
  /// **'아직 공유할 내용이 없어요'**
  String get shareNothing;

  /// No description provided for @imageDropHere.
  ///
  /// In ko, this message translates to:
  /// **'이미지를 놓아서 추가'**
  String get imageDropHere;

  /// No description provided for @imageBroken.
  ///
  /// In ko, this message translates to:
  /// **'이미지를 찾을 수 없습니다'**
  String get imageBroken;

  /// No description provided for @imageConverted.
  ///
  /// In ko, this message translates to:
  /// **'{name}: 1MB를 넘어 JPEG로 줄였습니다 ({before} → {after})'**
  String imageConverted(String name, String before, String after);

  /// No description provided for @imageStillLarge.
  ///
  /// In ko, this message translates to:
  /// **'{name}: 최대한 줄였지만 여전히 1MB가 넘습니다 ({size})'**
  String imageStillLarge(String name, String size);

  /// No description provided for @imageAnimatedTooLarge.
  ///
  /// In ko, this message translates to:
  /// **'{name}: 움직이는 이미지는 줄일 수 없어서 1MB를 넘는 파일은 추가하지 못했습니다'**
  String imageAnimatedTooLarge(String name);

  /// No description provided for @imageUnsupported.
  ///
  /// In ko, this message translates to:
  /// **'{name}: 지원하지 않거나 읽을 수 없는 이미지입니다'**
  String imageUnsupported(String name);

  /// No description provided for @imageFailed.
  ///
  /// In ko, this message translates to:
  /// **'{name}: 이미지를 추가하지 못했습니다: {error}'**
  String imageFailed(String name, String error);

  /// No description provided for @boardCaptureSend.
  ///
  /// In ko, this message translates to:
  /// **'빠른 메모 저장'**
  String get boardCaptureSend;

  /// No description provided for @formatBold.
  ///
  /// In ko, this message translates to:
  /// **'굵게'**
  String get formatBold;

  /// No description provided for @formatItalic.
  ///
  /// In ko, this message translates to:
  /// **'기울임'**
  String get formatItalic;

  /// No description provided for @formatHeading.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get formatHeading;

  /// No description provided for @formatList.
  ///
  /// In ko, this message translates to:
  /// **'목록'**
  String get formatList;

  /// No description provided for @formatChecklist.
  ///
  /// In ko, this message translates to:
  /// **'체크리스트'**
  String get formatChecklist;

  /// No description provided for @formatQuote.
  ///
  /// In ko, this message translates to:
  /// **'인용'**
  String get formatQuote;

  /// No description provided for @formatLink.
  ///
  /// In ko, this message translates to:
  /// **'링크'**
  String get formatLink;

  /// No description provided for @imageTakePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 찍기'**
  String get imageTakePhoto;

  /// No description provided for @imageFromGallery.
  ///
  /// In ko, this message translates to:
  /// **'사진 보관함'**
  String get imageFromGallery;

  /// No description provided for @boardCaptureHint.
  ///
  /// In ko, this message translates to:
  /// **'생각나는 대로 쓰고 Enter를 누르세요'**
  String get boardCaptureHint;

  /// No description provided for @boardToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get boardToday;

  /// No description provided for @boardYesterday.
  ///
  /// In ko, this message translates to:
  /// **'어제'**
  String get boardYesterday;

  /// No description provided for @boardThisWeek.
  ///
  /// In ko, this message translates to:
  /// **'이번 주'**
  String get boardThisWeek;

  /// No description provided for @boardEarlier.
  ///
  /// In ko, this message translates to:
  /// **'이전'**
  String get boardEarlier;

  /// No description provided for @boardBookmarks.
  ///
  /// In ko, this message translates to:
  /// **'북마크'**
  String get boardBookmarks;

  /// No description provided for @noteBookmarkAdd.
  ///
  /// In ko, this message translates to:
  /// **'북마크'**
  String get noteBookmarkAdd;

  /// No description provided for @noteBookmarkRemove.
  ///
  /// In ko, this message translates to:
  /// **'북마크 해제'**
  String get noteBookmarkRemove;

  /// No description provided for @chipSynced.
  ///
  /// In ko, this message translates to:
  /// **'동기화됨'**
  String get chipSynced;

  /// No description provided for @chipPending.
  ///
  /// In ko, this message translates to:
  /// **'동기화 대기'**
  String get chipPending;

  /// No description provided for @chipConflict.
  ///
  /// In ko, this message translates to:
  /// **'충돌 사본'**
  String get chipConflict;

  /// No description provided for @editorBack.
  ///
  /// In ko, this message translates to:
  /// **'보드로 돌아가기'**
  String get editorBack;

  /// No description provided for @boardEmptyHint.
  ///
  /// In ko, this message translates to:
  /// **'위 입력창에 바로 쓰거나 새 메모를 만드세요.'**
  String get boardEmptyHint;

  /// No description provided for @loginAdvancedToken.
  ///
  /// In ko, this message translates to:
  /// **'토큰으로 로그인 (고급)'**
  String get loginAdvancedToken;

  /// No description provided for @loginBrowserFirst.
  ///
  /// In ko, this message translates to:
  /// **'브라우저에서 GitHub 계정으로 승인하면 끝납니다. 토큰을 만들거나 보관할 필요가 없습니다.'**
  String get loginBrowserFirst;

  /// No description provided for @loginRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get loginRetry;

  /// No description provided for @repoSuggested.
  ///
  /// In ko, this message translates to:
  /// **'Notes2Hub 저장소'**
  String get repoSuggested;

  /// No description provided for @repoSuggestedHint.
  ///
  /// In ko, this message translates to:
  /// **'이 계정에서 Notes2Hub가 쓰던 저장소입니다. 다른 PC에서 쓰던 메모를 이어서 쓰려면 연결하세요.'**
  String get repoSuggestedHint;

  /// No description provided for @repoUseThis.
  ///
  /// In ko, this message translates to:
  /// **'이 저장소로 연결'**
  String get repoUseThis;

  /// No description provided for @windowTooltip.
  ///
  /// In ko, this message translates to:
  /// **'창 배치'**
  String get windowTooltip;

  /// No description provided for @windowDockLeft.
  ///
  /// In ko, this message translates to:
  /// **'화면 왼쪽에 붙이기'**
  String get windowDockLeft;

  /// No description provided for @windowDockRight.
  ///
  /// In ko, this message translates to:
  /// **'화면 오른쪽에 붙이기'**
  String get windowDockRight;

  /// No description provided for @windowUndock.
  ///
  /// In ko, this message translates to:
  /// **'원래 크기로'**
  String get windowUndock;

  /// No description provided for @moreTooltip.
  ///
  /// In ko, this message translates to:
  /// **'더 보기'**
  String get moreTooltip;

  /// No description provided for @settingsWindow.
  ///
  /// In ko, this message translates to:
  /// **'창'**
  String get settingsWindow;

  /// No description provided for @settingsWindowDock.
  ///
  /// In ko, this message translates to:
  /// **'화면에 붙이기'**
  String get settingsWindowDock;

  /// No description provided for @settingsDockNone.
  ///
  /// In ko, this message translates to:
  /// **'안 붙임'**
  String get settingsDockNone;

  /// No description provided for @settingsDockLeft.
  ///
  /// In ko, this message translates to:
  /// **'왼쪽'**
  String get settingsDockLeft;

  /// No description provided for @settingsDockRight.
  ///
  /// In ko, this message translates to:
  /// **'오른쪽'**
  String get settingsDockRight;

  /// No description provided for @settingsAutoExpand.
  ///
  /// In ko, this message translates to:
  /// **'편집할 때 창을 자동으로 넓히기'**
  String get settingsAutoExpand;

  /// No description provided for @settingsAutoExpandHint.
  ///
  /// In ko, this message translates to:
  /// **'창이 화면 가장자리에 붙어 있으면, 메모를 열 때 폭을 넓히고 보드로 돌아오면 원래대로 되돌립니다.'**
  String get settingsAutoExpandHint;

  /// No description provided for @noteMovedToTrash.
  ///
  /// In ko, this message translates to:
  /// **'\'{title}\' 메모를 휴지통으로 옮겼습니다'**
  String noteMovedToTrash(String title);

  /// No description provided for @commonUndo.
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get commonUndo;

  /// No description provided for @trashTooltip.
  ///
  /// In ko, this message translates to:
  /// **'휴지통'**
  String get trashTooltip;

  /// No description provided for @trashEmpty.
  ///
  /// In ko, this message translates to:
  /// **'휴지통이 비어 있습니다'**
  String get trashEmpty;

  /// No description provided for @trashHint.
  ///
  /// In ko, this message translates to:
  /// **'휴지통의 메모는 30일이 지나면 완전히 삭제됩니다.'**
  String get trashHint;

  /// No description provided for @trashRestore.
  ///
  /// In ko, this message translates to:
  /// **'복원'**
  String get trashRestore;

  /// No description provided for @trashPurge.
  ///
  /// In ko, this message translates to:
  /// **'완전히 삭제'**
  String get trashPurge;

  /// No description provided for @trashPurgeConfirm.
  ///
  /// In ko, this message translates to:
  /// **'\'{title}\' 메모를 완전히 삭제할까요? 되돌릴 수 없습니다.'**
  String trashPurgeConfirm(String title);

  /// No description provided for @trashEmptyAll.
  ///
  /// In ko, this message translates to:
  /// **'휴지통 비우기'**
  String get trashEmptyAll;

  /// No description provided for @trashEmptyAllConfirm.
  ///
  /// In ko, this message translates to:
  /// **'휴지통의 메모 {count}개를 모두 완전히 삭제할까요? 되돌릴 수 없습니다.'**
  String trashEmptyAllConfirm(int count);

  /// No description provided for @trashDeletedAt.
  ///
  /// In ko, this message translates to:
  /// **'{date}에 삭제'**
  String trashDeletedAt(String date);

  /// No description provided for @historyTooltip.
  ///
  /// In ko, this message translates to:
  /// **'버전 기록'**
  String get historyTooltip;

  /// No description provided for @historyTitle.
  ///
  /// In ko, this message translates to:
  /// **'버전 기록'**
  String get historyTitle;

  /// No description provided for @historyHint.
  ///
  /// In ko, this message translates to:
  /// **'동기화할 때마다 그 시점의 내용이 기록됩니다. 저장만 한 변경은 아직 없습니다.'**
  String get historyHint;

  /// No description provided for @historyEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 기록이 없습니다. 동기화하면 이 메모의 버전이 쌓입니다.'**
  String get historyEmpty;

  /// No description provided for @historyLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'버전 기록을 불러오지 못했습니다: {error}'**
  String historyLoadFailed(String error);

  /// No description provided for @historyRestore.
  ///
  /// In ko, this message translates to:
  /// **'이 버전으로 되돌리기'**
  String get historyRestore;

  /// No description provided for @historyRestored.
  ///
  /// In ko, this message translates to:
  /// **'이전 버전을 편집기에 불러왔습니다. 저장하면 반영됩니다.'**
  String get historyRestored;

  /// No description provided for @historyNoSuchVersion.
  ///
  /// In ko, this message translates to:
  /// **'그 버전의 내용을 찾지 못했습니다.'**
  String get historyNoSuchVersion;

  /// No description provided for @formatStrike.
  ///
  /// In ko, this message translates to:
  /// **'취소선'**
  String get formatStrike;

  /// No description provided for @formatCode.
  ///
  /// In ko, this message translates to:
  /// **'인라인 코드'**
  String get formatCode;

  /// No description provided for @formatCodeBlock.
  ///
  /// In ko, this message translates to:
  /// **'코드 블록'**
  String get formatCodeBlock;

  /// No description provided for @formatNumbered.
  ///
  /// In ko, this message translates to:
  /// **'번호 목록'**
  String get formatNumbered;

  /// No description provided for @formatTable.
  ///
  /// In ko, this message translates to:
  /// **'표'**
  String get formatTable;

  /// No description provided for @formatRule.
  ///
  /// In ko, this message translates to:
  /// **'구분선'**
  String get formatRule;

  /// No description provided for @formatTidy.
  ///
  /// In ko, this message translates to:
  /// **'Markdown 정리 (붙여넣은 글의 줄바꿈·목록 정돈)'**
  String get formatTidy;

  /// No description provided for @formatNoteLink.
  ///
  /// In ko, this message translates to:
  /// **'메모 링크'**
  String get formatNoteLink;

  /// No description provided for @noteLinkPickerTitle.
  ///
  /// In ko, this message translates to:
  /// **'링크할 메모'**
  String get noteLinkPickerTitle;

  /// No description provided for @noteLinkSearchHint.
  ///
  /// In ko, this message translates to:
  /// **'제목 검색'**
  String get noteLinkSearchHint;

  /// No description provided for @noteLinkNone.
  ///
  /// In ko, this message translates to:
  /// **'링크할 메모가 없습니다'**
  String get noteLinkNone;

  /// No description provided for @backlinksLabel.
  ///
  /// In ko, this message translates to:
  /// **'이 메모를 가리키는 메모'**
  String get backlinksLabel;

  /// No description provided for @linksFixed.
  ///
  /// In ko, this message translates to:
  /// **'제목이 바뀌어 {count}개 메모의 링크를 고쳤습니다'**
  String linksFixed(int count);

  /// No description provided for @quickCaptureTitle.
  ///
  /// In ko, this message translates to:
  /// **'빠른 메모'**
  String get quickCaptureTitle;

  /// No description provided for @quickCaptureHint.
  ///
  /// In ko, this message translates to:
  /// **'Enter로 저장, Shift+Enter로 줄바꿈'**
  String get quickCaptureHint;

  /// No description provided for @settingsQuickCapture.
  ///
  /// In ko, this message translates to:
  /// **'빠른 메모 단축키 ({keys})'**
  String settingsQuickCapture(String keys);

  /// No description provided for @settingsQuickCaptureHint.
  ///
  /// In ko, this message translates to:
  /// **'다른 앱을 쓰는 중에도 눌러서 메모를 바로 적습니다. 앱이 실행 중일 때만 동작합니다.'**
  String get settingsQuickCaptureHint;

  /// No description provided for @settingsQuickCaptureTaken.
  ///
  /// In ko, this message translates to:
  /// **'다른 앱이 이미 이 단축키를 쓰고 있어 등록하지 못했습니다.'**
  String get settingsQuickCaptureTaken;

  /// No description provided for @settingsKeepRunning.
  ///
  /// In ko, this message translates to:
  /// **'창을 닫아도 백그라운드에서 계속 실행'**
  String get settingsKeepRunning;

  /// No description provided for @settingsKeepRunningHint.
  ///
  /// In ko, this message translates to:
  /// **'창의 닫기 버튼은 창만 숨기고, 단축키는 계속 동작합니다. 앱을 끝내려면 ⌘Q를 누르세요. Dock 아이콘을 누르면 창이 다시 열립니다.'**
  String get settingsKeepRunningHint;

  /// No description provided for @updateCheckMenuItem.
  ///
  /// In ko, this message translates to:
  /// **'업데이트 확인'**
  String get updateCheckMenuItem;

  /// No description provided for @updateChecking.
  ///
  /// In ko, this message translates to:
  /// **'업데이트를 확인하는 중…'**
  String get updateChecking;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 버전이 있습니다'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In ko, this message translates to:
  /// **'{appName} {latest} 버전이 나왔습니다. (현재 {current})'**
  String updateAvailableBody(String appName, String current, String latest);

  /// No description provided for @updateReleaseNotes.
  ///
  /// In ko, this message translates to:
  /// **'변경 내용'**
  String get updateReleaseNotes;

  /// 업데이트 알림의 변경 항목 아래. 개수 제한으로 뺀 항목이 있을 때.
  ///
  /// In ko, this message translates to:
  /// **'외 {count}건'**
  String updateMoreChanges(int count);

  /// No description provided for @updateViewReleaseNotes.
  ///
  /// In ko, this message translates to:
  /// **'릴리스 노트 보기'**
  String get updateViewReleaseNotes;

  /// No description provided for @updateNow.
  ///
  /// In ko, this message translates to:
  /// **'지금 업데이트'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get updateLater;

  /// No description provided for @updateSkipVersion.
  ///
  /// In ko, this message translates to:
  /// **'이 버전 건너뛰기'**
  String get updateSkipVersion;

  /// No description provided for @updateDownloading.
  ///
  /// In ko, this message translates to:
  /// **'내려받는 중…'**
  String get updateDownloading;

  /// No description provided for @updateVerifying.
  ///
  /// In ko, this message translates to:
  /// **'파일을 확인하는 중…'**
  String get updateVerifying;

  /// No description provided for @updateDownloadProgress.
  ///
  /// In ko, this message translates to:
  /// **'{received} / {total}'**
  String updateDownloadProgress(String received, String total);

  /// No description provided for @updateCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get updateCancel;

  /// No description provided for @updateFailedTitle.
  ///
  /// In ko, this message translates to:
  /// **'업데이트하지 못했습니다'**
  String get updateFailedTitle;

  /// No description provided for @updateCheckFailedTitle.
  ///
  /// In ko, this message translates to:
  /// **'업데이트를 확인하지 못했습니다'**
  String get updateCheckFailedTitle;

  /// No description provided for @updateErrorNetwork.
  ///
  /// In ko, this message translates to:
  /// **'업데이트 서버에 연결하지 못했습니다. 인터넷 연결을 확인한 뒤 다시 시도해 주세요.'**
  String get updateErrorNetwork;

  /// No description provided for @updateErrorChecksum.
  ///
  /// In ko, this message translates to:
  /// **'내려받은 파일이 올바르지 않아 설치하지 않았습니다. 잠시 뒤에 다시 시도해 주세요.'**
  String get updateErrorChecksum;

  /// No description provided for @updateErrorInstall.
  ///
  /// In ko, this message translates to:
  /// **'설치를 시작하지 못했습니다.'**
  String get updateErrorInstall;

  /// No description provided for @updateErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'업데이트 서버에서 예상하지 못한 응답을 받았습니다. 잠시 뒤에 다시 시도해 주세요.'**
  String get updateErrorGeneric;

  /// No description provided for @updateUpToDateTitle.
  ///
  /// In ko, this message translates to:
  /// **'최신 버전입니다'**
  String get updateUpToDateTitle;

  /// No description provided for @updateUpToDateBody.
  ///
  /// In ko, this message translates to:
  /// **'{version} 버전을 사용 중입니다.'**
  String updateUpToDateBody(String version);

  /// No description provided for @updateUnavailableTitle.
  ///
  /// In ko, this message translates to:
  /// **'직접 설치해 주세요'**
  String get updateUnavailableTitle;

  /// No description provided for @updateUnavailableBody.
  ///
  /// In ko, this message translates to:
  /// **'{latest} 버전이 있지만 앱에서 자동으로 설치할 수 없습니다. 릴리스 페이지에서 받아 주세요.'**
  String updateUnavailableBody(String latest);

  /// No description provided for @updateOpenReleasePage.
  ///
  /// In ko, this message translates to:
  /// **'릴리스 페이지 열기'**
  String get updateOpenReleasePage;

  /// No description provided for @updateBrowserDownloadTitle.
  ///
  /// In ko, this message translates to:
  /// **'브라우저에서 내려받습니다'**
  String get updateBrowserDownloadTitle;

  /// No description provided for @updateBrowserDownloadBody.
  ///
  /// In ko, this message translates to:
  /// **'브라우저가 새 버전 내려받기를 시작합니다. 받은 DMG를 열어 {appName} 을(를) Applications 폴더로 끌어다 놓아 주세요. 실행 중이면 종료한 뒤 덮어쓰세요.'**
  String updateBrowserDownloadBody(String appName);

  /// No description provided for @updateMacosOpenedTitle.
  ///
  /// In ko, this message translates to:
  /// **'설치 창이 열렸습니다'**
  String get updateMacosOpenedTitle;

  /// No description provided for @updateMacosOpenedBody.
  ///
  /// In ko, this message translates to:
  /// **'열린 창에서 {appName} 을(를) Applications 폴더로 끌어다 놓아 주세요. 실행 중이면 종료한 뒤 덮어쓰세요.'**
  String updateMacosOpenedBody(String appName);

  /// No description provided for @updateAndroidOpenedTitle.
  ///
  /// In ko, this message translates to:
  /// **'설치 화면을 열었습니다'**
  String get updateAndroidOpenedTitle;

  /// No description provided for @updateAndroidOpenedBody.
  ///
  /// In ko, this message translates to:
  /// **'설치 화면에서 업데이트를 눌러 주세요. 설치하는 동안 {appName} 이(가) 종료됩니다.'**
  String updateAndroidOpenedBody(String appName);

  /// No description provided for @updateAndroidPermissionTitle.
  ///
  /// In ko, this message translates to:
  /// **'설치 허용이 필요합니다'**
  String get updateAndroidPermissionTitle;

  /// No description provided for @updateAndroidPermissionBody.
  ///
  /// In ko, this message translates to:
  /// **'열린 설정 화면에서 {appName} 의 앱 설치를 허용한 뒤, 돌아와서 계속을 눌러 주세요.'**
  String updateAndroidPermissionBody(String appName);

  /// No description provided for @updateContinueInstall.
  ///
  /// In ko, this message translates to:
  /// **'계속'**
  String get updateContinueInstall;

  /// No description provided for @updateWindowsInstallTitle.
  ///
  /// In ko, this message translates to:
  /// **'설치 프로그램을 열었습니다'**
  String get updateWindowsInstallTitle;

  /// No description provided for @updateWindowsInstallBody.
  ///
  /// In ko, this message translates to:
  /// **'설치하려면 {appName} 을(를) 종료해야 합니다. 설치 프로그램의 안내를 따라 주세요.'**
  String updateWindowsInstallBody(String appName);

  /// No description provided for @updateQuitApp.
  ///
  /// In ko, this message translates to:
  /// **'{appName} 종료'**
  String updateQuitApp(String appName);

  /// No description provided for @updateLinuxInstallTitle.
  ///
  /// In ko, this message translates to:
  /// **'설치를 준비했습니다'**
  String get updateLinuxInstallTitle;

  /// No description provided for @updateLinuxInstallBody.
  ///
  /// In ko, this message translates to:
  /// **'{appName} 을(를) 종료하고 설치합니다. 설치가 끝나면 자동으로 다시 시작됩니다.'**
  String updateLinuxInstallBody(String appName);

  /// No description provided for @updateQuitAndInstall.
  ///
  /// In ko, this message translates to:
  /// **'종료하고 설치'**
  String get updateQuitAndInstall;

  /// No description provided for @reminderTitle.
  ///
  /// In ko, this message translates to:
  /// **'알람'**
  String get reminderTitle;

  /// No description provided for @reminderTooltip.
  ///
  /// In ko, this message translates to:
  /// **'알람'**
  String get reminderTooltip;

  /// No description provided for @reminderSet.
  ///
  /// In ko, this message translates to:
  /// **'알람 설정'**
  String get reminderSet;

  /// No description provided for @reminderClear.
  ///
  /// In ko, this message translates to:
  /// **'알람 끄기'**
  String get reminderClear;

  /// No description provided for @reminderPast.
  ///
  /// In ko, this message translates to:
  /// **'지난 시각에는 알람을 맞출 수 없어요'**
  String get reminderPast;

  /// No description provided for @reminderDone.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get reminderDone;

  /// No description provided for @reminderSnooze.
  ///
  /// In ko, this message translates to:
  /// **'10분 뒤'**
  String get reminderSnooze;

  /// No description provided for @reminderOpen.
  ///
  /// In ko, this message translates to:
  /// **'메모 열기'**
  String get reminderOpen;

  /// No description provided for @syncNotConnectedDrive.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive 연결'**
  String get syncNotConnectedDrive;

  /// No description provided for @syncMoved.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive로 옮겨야 함'**
  String get syncMoved;

  /// No description provided for @syncMovedDetail.
  ///
  /// In ko, this message translates to:
  /// **'다른 기기에서 메모를 Google Drive로 옮겼습니다. 눌러서 이 기기도 옮기세요.'**
  String get syncMovedDetail;

  /// No description provided for @syncUpdateRequired.
  ///
  /// In ko, this message translates to:
  /// **'앱 업데이트 필요'**
  String get syncUpdateRequired;

  /// No description provided for @syncUpdateRequiredDetail.
  ///
  /// In ko, this message translates to:
  /// **'동기화 데이터가 Notes2Hub {version}에서 만든 새 형식입니다. 메모를 보호하려고 동기화를 멈췄습니다. 앱을 업데이트하세요.'**
  String syncUpdateRequiredDetail(String version);

  /// No description provided for @settingsDrive.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive'**
  String get settingsDrive;

  /// No description provided for @settingsDriveLogin.
  ///
  /// In ko, this message translates to:
  /// **'Google 계정으로 로그인'**
  String get settingsDriveLogin;

  /// No description provided for @settingsDriveMigrate.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive로 옮기기'**
  String get settingsDriveMigrate;

  /// No description provided for @settingsDriveMigrateHint.
  ///
  /// In ko, this message translates to:
  /// **'지금은 GitHub 저장소로 동기화합니다. Google Drive로 옮기면 로그인만으로 모든 기기에서 이어서 쓸 수 있습니다.'**
  String get settingsDriveMigrateHint;

  /// No description provided for @settingsDriveSignedIn.
  ///
  /// In ko, this message translates to:
  /// **'{email} 계정의 Google Drive로 동기화합니다'**
  String settingsDriveSignedIn(String email);

  /// No description provided for @settingsDriveSignedOut.
  ///
  /// In ko, this message translates to:
  /// **'로그인하면 Google Drive의 Notes2Hub 폴더로 메모를 동기화합니다'**
  String get settingsDriveSignedOut;

  /// No description provided for @driveUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'이 빌드에는 Google 로그인 설정이 없어 Google Drive를 쓸 수 없습니다.'**
  String get driveUnavailable;

  /// No description provided for @driveConnectTitle.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive 연결'**
  String get driveConnectTitle;

  /// No description provided for @driveSignInHint.
  ///
  /// In ko, this message translates to:
  /// **'브라우저에서 Google 계정을 고르고 승인하세요. 끝나면 자동으로 이어집니다.'**
  String get driveSignInHint;

  /// No description provided for @driveScopeHint.
  ///
  /// In ko, this message translates to:
  /// **'Notes2Hub는 자기가 만든 파일만 볼 수 있고, Drive의 다른 파일은 볼 수 없습니다.'**
  String get driveScopeHint;

  /// No description provided for @driveSignInDonePage.
  ///
  /// In ko, this message translates to:
  /// **'로그인했습니다. 이 창을 닫고 Notes2Hub로 돌아가세요.'**
  String get driveSignInDonePage;

  /// No description provided for @driveReopenBrowser.
  ///
  /// In ko, this message translates to:
  /// **'브라우저 다시 열기'**
  String get driveReopenBrowser;

  /// No description provided for @driveMigrateTitle.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive로 옮기기'**
  String get driveMigrateTitle;

  /// No description provided for @driveMigrateBody.
  ///
  /// In ko, this message translates to:
  /// **'GitHub 저장소의 메모와 이미지를 모두 Google Drive로 옮깁니다. 이 기기의 메모와 GitHub의 기록은 지워지지 않습니다.\n\n옮긴 뒤에는 GitHub로 동기화하지 않습니다. 다른 기기에서는 앱을 업데이트하고 같은 Google 계정으로 로그인하면 됩니다.'**
  String get driveMigrateBody;

  /// No description provided for @driveMigrateRequiredBody.
  ///
  /// In ko, this message translates to:
  /// **'다른 기기({device})에서 메모를 Google Drive로 옮겼습니다. GitHub 동기화는 멈췄습니다.\n\n같은 Google 계정({account})으로 로그인하면 이 기기에만 있던 변경까지 합쳐서 이어서 쓸 수 있습니다.'**
  String driveMigrateRequiredBody(String device, String account);

  /// No description provided for @driveArchive.
  ///
  /// In ko, this message translates to:
  /// **'GitHub 저장소를 읽기 전용(보관)으로 바꾸기'**
  String get driveArchive;

  /// No description provided for @driveArchiveHint.
  ///
  /// In ko, this message translates to:
  /// **'업데이트하지 않은 기기가 GitHub에 계속 올리지 못하게 막습니다. GitHub 설정에서 언제든 되돌릴 수 있습니다. 저장소를 다른 용도로도 쓴다면 끄세요.'**
  String get driveArchiveHint;

  /// No description provided for @driveMigrateStart.
  ///
  /// In ko, this message translates to:
  /// **'로그인하고 옮기기'**
  String get driveMigrateStart;

  /// No description provided for @driveLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get driveLater;

  /// No description provided for @driveStepGitHub.
  ///
  /// In ko, this message translates to:
  /// **'GitHub에서 최신 메모를 가져오는 중…'**
  String get driveStepGitHub;

  /// No description provided for @driveStepUpload.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive와 맞추는 중…'**
  String get driveStepUpload;

  /// No description provided for @driveStepUploadCount.
  ///
  /// In ko, this message translates to:
  /// **'Google Drive와 맞추는 중… {done}/{total}'**
  String driveStepUploadCount(int done, int total);

  /// No description provided for @driveStepMark.
  ///
  /// In ko, this message translates to:
  /// **'GitHub에 이전 표시를 남기는 중…'**
  String get driveStepMark;

  /// No description provided for @driveMigrated.
  ///
  /// In ko, this message translates to:
  /// **'메모를 Google Drive로 옮겼습니다'**
  String get driveMigrated;

  /// No description provided for @driveFailed.
  ///
  /// In ko, this message translates to:
  /// **'완료하지 못했습니다: {error}\n메모는 그대로 있습니다. 다시 시도하면 이어서 합니다.'**
  String driveFailed(String error);

  /// No description provided for @driveNeedsGitHub.
  ///
  /// In ko, this message translates to:
  /// **'옮기기 전에 GitHub의 최신 메모를 받아야 하는데 GitHub 로그인이 만료됐습니다.'**
  String get driveNeedsGitHub;

  /// No description provided for @driveWrongAccount.
  ///
  /// In ko, this message translates to:
  /// **'다른 기기가 옮긴 메모가 이 Google 계정에 없습니다. {account} 계정으로 로그인하세요.'**
  String driveWrongAccount(String account);

  /// No description provided for @driveOtherAccount.
  ///
  /// In ko, this message translates to:
  /// **'다른 계정으로 로그인'**
  String get driveOtherAccount;

  /// No description provided for @driveUseThisAccount.
  ///
  /// In ko, this message translates to:
  /// **'이 계정으로 계속'**
  String get driveUseThisAccount;

  /// No description provided for @driveHandoffPending.
  ///
  /// In ko, this message translates to:
  /// **'메모는 Google Drive로 옮겼지만 GitHub에 이전 표시를 아직 남기지 못해 다른 기기가 알 수 없습니다. 자동으로 다시 시도합니다. {error}'**
  String driveHandoffPending(String error);

  /// No description provided for @driveHandoffSkip.
  ///
  /// In ko, this message translates to:
  /// **'표시하지 않고 GitHub 연결 해제'**
  String get driveHandoffSkip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
