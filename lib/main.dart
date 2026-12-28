// From jejezz/application-release-templates common/ @ conventions-v1.
//
// 새 앱의 시작점. 규약이 요구하는 연결을 한곳에 모았다:
//   창 크기(window_manager) · 추가 라이선스 · 설정 로드 · 라이트/다크 ·
//   언어 해석 · macOS 앱 메뉴 About · 앱 바 [테마 | 언어 | 정보] · 빈 상태.
// 기존 앱에는 통째로 덮어쓰지 말고 필요한 부분만 옮긴다.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:git2dart/git2dart.dart' show PlatformSpecific;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'about/about_dialog.dart';
import 'about/app_menu_bar.dart';
import 'about/extra_licenses.dart';
import 'app_identity.dart';
import 'l10n/app_localizations.dart';
import 'auth/token_store.dart';
import 'drive/drive_api.dart';
import 'drive/drive_sync_engine.dart';
import 'drive/google_auth.dart';
import 'drive/google_config.dart';
import 'images/asset_store.dart';
import 'notes/app_paths.dart';
import 'notes/note_store.dart';
import 'notes/notes_controller.dart';
import 'notes/note.dart';
import 'notes/reminder_notifications.dart';
import 'notes/reminder_service.dart';
import 'notes/sandbox_migration.dart';
import 'screens/reminder_dialogs.dart';
import 'screens/notes_screen.dart';
import 'sync/ca_bundle.dart';
import 'sync/device_label.dart';
import 'sync/file_limit.dart';
import 'sync/libgit2_engine.dart';
import 'sync/sync_service.dart';
import 'window/quick_capture.dart';
import 'window/title_bar_style.dart';
import 'window/window_layout.dart';
import 'settings/app_settings.dart';
import 'theme/app_theme.dart';
import 'update/android_update.dart';
import 'update/update_scope.dart';
import 'update/update_service.dart';

final bool _isDesktop = Platform.isMacOS || Platform.isWindows || Platform.isLinux;

Future<void> main() async {
  try {
    await _main();
  } catch (e, st) {
    // 시작 중 예외로 main이 끝나면 화면이 아무것도 그려지지 않는다 (iOS 릴리스에서 libgit2 심볼이 지워졌을 때 흰 화면이었다).
    // 원인을 볼 수 있게 오류 화면을 띄운다.
    runApp(_StartupError(error: '$e\n\n$st'));
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SelectableText('${AppIdentity.displayName} could not start.\n\n$error'),
        ),
      ),
    ),
  );
}

Future<void> _main() async {
  WidgetsFlutterBinding.ensureInitialized();
  raiseOpenFileLimit();
  registerExtraLicenses();
  // 모바일은 libgit2 로딩·Android CA 설정이 먼저 필요하다 (데스크톱에서는 아무 일도 하지 않는다).
  await PlatformSpecific.initialize();

  final prefs = await SharedPreferences.getInstance();
  final home = Platform.environment['HOME'];
  if (Platform.isMacOS && home != null) {
    // 설정과 메모를 읽기 전에 해야 한다.
    await SandboxMigration(
      home: home,
      bundleId: (await PackageInfo.fromPlatform()).packageName,
      target: await appDataDir(),
    ).run(prefs);
  }
  WindowLayout? windowLayout;
  Future<void> Function()? showWindow;
  if (_isDesktop) {
    await windowManager.ensureInitialized();
    final layout = WindowLayout(prefs: prefs, port: DesktopWindowPort());
    windowLayout = layout;
    // ui-ux.md §5: 최소 크기는 960×600 이하. 이 앱은 화면 가장자리에 세로로 붙여 쓰는 메모 앱이라
    // 훨씬 좁게(320) 줄일 수 있다. 크기·위치는 직접 정하지 않고 저장된 값(또는 도킹)을 복원한다.
    const options = WindowOptions(minimumSize: Size(320, 420), title: AppIdentity.displayName);
    final placed = Completer<void>();
    await windowManager.waitUntilReadyToShow(options, () async {
      await layout.restore(); // 창을 보이기 전에 위치·크기를 맞춘다 (깜빡임 방지)
      placed.complete();
    });
    // 첫 프레임이 그려진 뒤에 보여야 깜빡이지 않는다 (window-placement.md §5).
    showWindow = () async {
      await placed.future;
      await _nextFrame();
      windowManager.addListener(layout);
      await windowManager.show();
      await windowManager.focus();
    };
  }

  final settings = await AppSettings.load();
  // 지금은 로컬 폴더. Phase 2에서 notes/ 가 GitHub 저장소 클론 안으로 옮겨간다 (docs/PLAN.md §4).
  final base = await appDataDir();
  final notes = NotesController(NoteStore(
    notesDir: Directory('${base.path}/data/notes'),
    draftsDir: Directory('${base.path}/drafts'),
  ));
  final assets = AssetStore(Directory('${base.path}/data/assets'));
  final engine = LibGit2Engine(dir: Directory('${base.path}/data'), caCertPath: await ensureCaBundle(base));
  final sync = SyncService(
    prefs: prefs,
    tokens: SecureTokenStore(),
    engine: engine,
    notes: notes,
    drive: await _driveBackend(base),
    deviceLabel: await readDeviceLabel(),
  );
  QuickCaptureHotkey? quickCapture;
  if (_isDesktop) {
    quickCapture = QuickCaptureHotkey(prefs: prefs);
    await quickCapture.init();
  }
  // iOS 이거나 UPDATE_SERVER 가 비어 있으면 null — 업데이트 확인 없음.
  final updates = await UpdateService.create(
    installer: Platform.isAndroid ? androidUpdateInstaller() : null,
    tempRoot: Platform.isAndroid ? await androidUpdateDirectory() : null,
  );
  // UpdateScope 는 MaterialApp 위 — 정보 창이 이것을 읽어 "업데이트 확인" 단추를 붙인다.
  runApp(UpdateScope(
    service: updates,
    child: App(settings: settings, notes: notes, sync: sync, assets: assets, windowLayout: windowLayout, quickCapture: quickCapture, updates: updates),
  ));

  if (showWindow != null) {
    final show = showWindow;
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(show()));
  }
}

/// Google OAuth 값이 들어 있는 빌드에서만 있다 (docs/GOOGLE_DRIVE_SETUP.md).
Future<DriveBackend?> _driveBackend(Directory base) async {
  // 갱신 토큰은 받은 클라이언트로만 쓸 수 있으므로 한 기기는 늘 같은 것을 쓴다.
  final clientId = _isDesktop ? kGoogleClientId : kGoogleDeviceClientId;
  if (clientId.isEmpty) return null;
  final auth = GoogleAuth(
    clientId: clientId,
    clientSecret: _isDesktop ? kGoogleClientSecret : kGoogleDeviceClientSecret,
    tokens: SecureTokenStore(key: 'google_refresh_token'),
  );
  return DriveBackend(
    auth: auth,
    engine: DriveSyncEngine(
      dir: Directory('${base.path}/data'),
      stateFile: File('${base.path}/drive_state.json'),
      api: DriveApi(auth.accessToken, onUnauthorized: auth.invalidateAccess),
      appVersion: (await PackageInfo.fromPlatform()).version,
    ),
  );
}

/// 다음 프레임이 그려질 때까지 기다린다.
Future<void> _nextFrame() {
  final completer = Completer<void>();
  WidgetsBinding.instance.addPostFrameCallback((_) => completer.complete());
  WidgetsBinding.instance.scheduleFrame();
  return completer.future;
}

class App extends StatefulWidget {
  const App({
    super.key,
    required this.settings,
    required this.notes,
    required this.sync,
    required this.assets,
    this.windowLayout,
    this.quickCapture,
    this.updates,
  });

  final AppSettings settings;
  final NotesController notes;
  final SyncService sync;
  final AssetStore assets;
  final WindowLayout? windowLayout;
  final QuickCaptureHotkey? quickCapture;

  /// 시작할 때 새 버전을 확인한다. null 이면 업데이트 확인을 쓰지 않는다.
  final UpdateService? updates;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final ReminderService _reminders = ReminderService(widget.notes, scheduler: createOsReminderScheduler());
  StreamSubscription<Note>? _reminderEvents;
  Future<void> _reminderQueue = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.settings.addListener(_syncTitleBar);
    _syncTitleBar();
    _loadNotes();
    widget.updates?.startAutomaticCheck(_navigatorKey);
  }

  Future<void> _loadNotes() async {
    try {
      await widget.notes.load();
      _reminderEvents = _reminders.due.listen((n) => _reminderQueue = _reminderQueue.then((_) => _alert(n)));
      _reminders.start();
      // 어떤 메모도 참조하지 않는 오래된 첨부를 정리한다 (7일 지난 것만).
      unawaited(widget.assets.collectOrphans(widget.notes.referencedAssets));
      // 메모를 읽은 뒤에 연결 상태를 복원한다 — 시작 pull이 끝나면 목록을 다시 읽는다.
      await widget.sync.init();
    } catch (e) {
      // 목록을 못 읽어도 앱은 열린다 — 빈 상태로 시작하고 원인을 알린다.
      widget.notes.markLoaded();
      final context = _navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).noteLoadFailed('$e'))));
      }
    }
  }

  /// 알람이 울린 메모를 띄운다. 여러 개가 겹치면 하나씩 차례로 (큐).
  Future<void> _alert(Note n) async {
    final current = widget.notes.noteById(n.id);
    if (current?.remindAt != n.remindAt) return; // 기다리는 사이 다른 기기·화면에서 처리됐다
    if (_isDesktop) {
      // 가려져 있거나 다른 창 뒤에 있어도 알람이 보이게 한다.
      await windowManager.show();
      await windowManager.focus();
    }
    final context = _navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final action = await showReminderAlert(context, n);
    switch (action) {
      case ReminderAction.snooze:
        await widget.notes.setReminder(n.id, DateTime.now().add(const Duration(minutes: 10)));
      case ReminderAction.open:
        await widget.notes.setReminder(n.id, null);
        widget.notes.select(n.id);
      case ReminderAction.done:
        await widget.notes.setReminder(n.id, null);
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _reminderEvents?.cancel();
    _reminders.dispose();
    widget.settings.removeListener(_syncTitleBar);
    widget.sync.dispose();
    widget.notes.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _syncTitleBar();

  /// 제목 표시줄의 밝기(theming.md §4)와 색(title-bar.md)을 앱 테마에 맞춘다.
  void _syncTitleBar() {
    if (!_isDesktop || Platform.isLinux) return;
    final brightness = switch (widget.settings.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => WidgetsBinding.instance.platformDispatcher.platformBrightness,
    };
    unawaited(windowManager.setBrightness(brightness));
    final palette = widget.settings.accentPalette;
    unawaited(applyTitleBarStyle(
      brightness == Brightness.dark ? AppTheme.dark(palette: palette) : AppTheme.light(palette: palette),
    ));
  }

  void _showAbout() {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    final l10n = AppLocalizations.of(context);
    showAppAboutDialog(context, tagline: l10n.aboutTagline, description: l10n.aboutDescription);
  }

  void _checkForUpdates() {
    final context = _navigatorKey.currentContext;
    if (context != null) widget.updates?.checkManually(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      settings: widget.settings,
      child: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) => MaterialApp(
          navigatorKey: _navigatorKey,
          title: AppIdentity.displayName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(dense: _isDesktop, palette: widget.settings.accentPalette),
          darkTheme: AppTheme.dark(dense: _isDesktop, palette: widget.settings.accentPalette),
          themeMode: widget.settings.themeMode,
          locale: widget.settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          localeResolutionCallback: AppSettings.resolveLocale,
          builder: (context, child) => AppMenuBar(
            onAbout: _showAbout,
            onCheckForUpdates: widget.updates == null ? null : _checkForUpdates,
            child: child!,
          ),
          home: NotesScreen(controller: widget.notes, sync: widget.sync, assets: widget.assets, windowLayout: widget.windowLayout, quickCapture: widget.quickCapture, onAbout: _showAbout),
        ),
      ),
    );
  }
}
