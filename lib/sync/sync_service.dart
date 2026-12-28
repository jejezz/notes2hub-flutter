import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ValueListenable, setEquals;
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/token_store.dart';
import '../drive/drive_api.dart';
import '../drive/drive_sync_engine.dart';
import '../drive/google_auth.dart';
import '../github/github_api.dart';
import '../notes/note.dart';
import '../notes/notes_controller.dart';
import 'data_format.dart';
import 'sync_models.dart';

/// Google Drive 동기화에 필요한 것. Client ID가 없는 빌드에서는 없다.
class DriveBackend {
  const DriveBackend({required this.auth, required this.engine});

  final GoogleAuth auth;
  final DriveSyncEngine engine;
}

enum MigrationStep { github, upload, mark }

/// 다른 기기가 옮겨 놓은 폴더가 이 Google 계정에 없다 — 다른 계정으로 로그인했을 가능성이 크다.
class WrongDriveAccountException implements Exception {
  const WrongDriveAccountException(this.expected);

  /// 옮긴 계정의 가린 주소.
  final String expected;

  @override
  String toString() => 'The notes were moved to another Google account ($expected)';
}

/// 로그인·저장소 연결·동기화 상태를 한곳에서 관리한다 (docs/PLAN.md §5).
///
/// 저장(로컬)과 동기화(git)는 별개다: 이 서비스는 저장된 파일만 다루고,
/// 동기화는 수동(기본) 또는 저장 후 30초 자동이다. 가져오기(pull)는 앱 시작·창 복귀·5분 주기.
class SyncService extends ChangeNotifier with WidgetsBindingObserver {
  SyncService({
    required this._prefs,
    required this._tokens,
    required this._engine,
    required this._notes,
    this._drive,
    GitHubApi Function(String token)? apiFactory,
    this.autoSyncDelay = const Duration(seconds: 30),
    this.pullInterval = const Duration(minutes: 5),
    this.retryDelays = const [Duration(seconds: 30), Duration(minutes: 1), Duration(minutes: 2), Duration(minutes: 5)],
    String? deviceLabel,
  })  : _apiFactory = apiFactory ?? GitHubApi.new,
        deviceLabel = deviceLabel ?? _defaultDeviceLabel() {
    _notes.onLocalChange = _onLocalChange;
  }

  static const _kLogin = 'gh_login';
  static const _kUserId = 'gh_user_id';
  static const _kName = 'gh_name';
  static const _kLoginAt = 'gh_login_at';
  static const _kRepoName = 'repo_full_name';
  static const _kRepoUrl = 'repo_url';
  static const _kAutoSync = 'auto_sync';
  static const _kDriveEmail = 'drive_email';
  static const _kDriveActive = 'drive_active';
  static const _kPrompted = 'drive_prompted';
  static const _kHandoff = 'gh_handoff';

  static String _defaultDeviceLabel() {
    try {
      return Platform.localHostname;
    } catch (_) {
      return 'device';
    }
  }

  final SharedPreferences _prefs;
  final TokenStore _tokens;
  final SyncEngine _engine;
  final NotesController _notes;
  final DriveBackend? _drive;
  final GitHubApi Function(String token) _apiFactory;
  final Duration autoSyncDelay;
  final Duration pullInterval;

  /// 자동 모드에서 동기화가 실패(오프라인 등)했을 때 다시 시도하는 간격. 마지막 값을 반복한다.
  final List<Duration> retryDelays;
  final String deviceLabel;

  String? _token;
  bool _syncing = false;
  bool _offline = false;
  bool _needsReauth = false;
  bool _tokenUnreadable = false;
  bool _remoteAhead = false;
  MoveMarker? _moved;
  String? _updateRequired;
  String? _handoffError;
  bool _handingOff = false;
  String? _error;
  DateTime? _lastSync;
  int _pending = 0;
  bool _unpushed = false;
  Set<String> _pendingNotes = const {};
  int _retryStep = 0;
  Future<void> _tail = Future.value();
  Timer? _retryTimer, _tick;
  int _lastConflictCopies = 0;
  Timer? _autoTimer, _pullTimer, _pendingTimer;
  final _events = StreamController<SyncEvent>.broadcast();

  Stream<SyncEvent> get events => _events.stream;

  // ---- 상태 -----------------------------------------------------------------

  String? get login => _prefs.getString(_kLogin);
  String? get repoFullName => _prefs.getString(_kRepoName);
  String? get repoUrl => _prefs.getString(_kRepoUrl);
  bool get autoSync => _prefs.getBool(_kAutoSync) ?? false;

  /// GitHub에 로그인했는가.
  bool get loggedIn => _token != null && login != null;

  /// 동기화할 수 있는가 (Drive로 옮겼으면 Drive, 아니면 예전 GitHub 저장소).
  bool get connected => driveActive ? (_drive?.auth.signedIn ?? false) : loggedIn && repoUrl != null;

  /// 이 빌드에서 Google Drive를 쓸 수 있는가.
  bool get driveAvailable => _drive != null;

  /// 메모를 Google Drive로 동기화하고 있는가.
  bool get driveActive => _prefs.getBool(_kDriveActive) ?? false;
  bool get driveSignedIn => _drive?.auth.signedIn ?? false;
  String? get driveEmail => _prefs.getString(_kDriveEmail);

  /// 아직 예전 GitHub 저장소를 쓰고 있어 옮길 것이 있다.
  bool get canMigrate => driveAvailable && !driveActive && repoUrl != null;

  /// 다른 기기가 이미 Drive로 옮겼다 — GitHub 동기화는 멈추고 이 기기도 옮겨야 한다.
  MoveMarker? get moved => driveActive ? null : _moved;
  bool get migrationRequired => moved != null && repoUrl != null;

  /// 동기화 데이터가 이 앱보다 새 형식이다. 값은 필요한 앱 버전.
  String? get updateRequired => _updateRequired;

  /// Drive로는 옮겼지만 GitHub에 이전 표시를 아직 남기지 못했다 (오프라인 등). 성공할 때까지 다시 시도한다.
  bool get handoffPending => _prefs.containsKey(_kHandoff);
  String? get handoffError => _handoffError;

  /// 옮긴 뒤 GitHub 저장소를 읽기 전용으로 바꿔도 되는가: 메모 말고 다른 것이 든 저장소면 권하지 않는다.
  Future<bool> repoIsNotesOnly() async {
    const own = {'.git', 'notes', 'assets', '.notes2hub', 'readme.md', 'license', '.gitignore', '.gitattributes'};
    try {
      final dir = _drive!.engine.dir;
      return await dir.list().every((e) => own.contains(e.path.split(RegExp(r'[\\/]')).last.toLowerCase()));
    } catch (_) {
      return false;
    }
  }

  /// Drive와 주고받는 중이면 (끝낸 파일 수, 전체).
  ValueListenable<(int, int)?> get driveProgress => _drive!.engine.progress;

  /// Drive로 옮기라는 권유를 이미 보여줬는가 (한 번만 띄운다).
  bool get migrationPrompted => _prefs.getBool(_kPrompted) ?? false;
  Future<void> setMigrationPrompted() => _prefs.setBool(_kPrompted, true);

  /// 어디로 동기화하는지 (상태 버튼의 도움말).
  String? get targetLabel => driveActive ? 'Google Drive${driveEmail == null ? '' : ' · $driveEmail'}' : repoFullName;

  SyncEngine get _active => driveActive ? _drive!.engine : _engine;
  bool get syncing => _syncing;
  bool get offline => _offline;

  /// 토큰이 거절됐다 — 다시 로그인해야 한다.
  bool get needsReauth => _needsReauth;

  /// 로그인한 적이 있는데 보안 저장소를 읽지 못했다 (키체인 잠김·접근 거부). 로그아웃된 것이 아니므로
  /// 다시 로그인하지 않고 [retryLogin]으로 다시 읽으면 된다.
  bool get tokenUnreadable => _tokenUnreadable;

  /// 원격에 아직 받지 못한 변경이 있다 (저장된 변경이 있어 자동으로 가져오지 못함).
  bool get remoteAhead => _remoteAhead;
  String? get error => _error;
  DateTime? get lastSync => _lastSync;

  /// 저장했지만 아직 동기화(커밋)하지 않은 파일 수.
  int get pending => _pending;

  /// 커밋은 했지만 아직 push하지 못한 것이 있다 (오프라인 등으로 동기화가 중간에 실패).
  bool get unpushed => _unpushed;

  /// 아직 원격에 반영되지 않은 메모 id들 — 보드 카드의 동기화 상태 표시용.
  Set<String> get pendingNotes => _pendingNotes;

  /// 동기화할 것이 남았는가 — 상태 표시와 자동 재시도의 기준.
  bool get hasPendingWork => _pending > 0 || _unpushed;

  /// 마지막 동기화에서 만든 충돌 사본 수 (알림용).
  int get lastConflictCopies => _lastConflictCopies;

  GitIdentity? get _identity {
    final l = login;
    if (l == null) return null;
    final id = _prefs.getInt(_kUserId) ?? 0;
    final name = _prefs.getString(_kName);
    return GitIdentity(
      name: (name == null || name.isEmpty) ? l : name,
      email: '$id+$l@users.noreply.github.com',
    );
  }

  // ---- 수명 -----------------------------------------------------------------

  Future<void> init() async {
    await _readToken();
    WidgetsBinding.instance.addObserver(this);
    await _resumeConnection();
    // "3분 전" 같은 표시가 멈춰 있지 않게 주기적으로 다시 그린다.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_lastSync != null) notifyListeners();
    });
    notifyListeners();
  }

  Future<void> _readToken() async {
    try {
      if (driveEmail != null) await _drive?.auth.load();
      // 로그아웃한 상태면 읽지 않는다 — 예전 자리에 남은 토큰을 되살리지 않는다.
      if (login != null) _token = await _tokens.read();
      _tokenUnreadable = false;
      _error = null;
    } catch (e) {
      _token = null;
      _tokenUnreadable = true;
      _error = '$e';
    }
  }

  Future<void> _resumeConnection() async {
    await _checkMoved();
    unawaited(_publishHandoff());
    if (!connected) return;
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(pullInterval, (_) => autoPull());
    await refreshPending();
    unawaited(autoPull());
  }

  /// 읽지 못한 토큰을 다시 읽고, 되면 연결을 이어간다. 키체인 접근 창이 되풀이해 뜨지 않도록
  /// 사용자가 눌렀을 때만 부른다.
  Future<void> retryLogin() async {
    if (!_tokenUnreadable) return;
    await _readToken();
    notifyListeners();
    await _resumeConnection();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(autoPull());
    // 네트워크에 걸려 멈춘 git 작업이 있으면 VM 종료가 그것을 기다려 몇 분씩 붙잡힌다.
    // 저장은 이미 파일로 끝났고 git 쪽은 다음 동기화가 이어받으므로 바로 끝낸다.
    if (state == AppLifecycleState.detached && _syncing) exit(0);
  }

  bool _disposed = false;

  // 끝나지 않은 비동기 작업(시작 pull 등)이 dispose 뒤에 돌아와도 안전하게 무시한다.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  void _emit(SyncEvent e) {
    if (!_disposed) _events.add(e);
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _autoTimer?.cancel();
    _pullTimer?.cancel();
    _pendingTimer?.cancel();
    _retryTimer?.cancel();
    _tick?.cancel();
    _notes.onLocalChange = null;
    _events.close();
    super.dispose();
  }

  // ---- 로그인 / 저장소 -------------------------------------------------------

  /// 토큰을 검증하고(GET /user) 보안 저장소에 넣는다. 실패하면 [GitHubApiException].
  Future<void> loginWithToken(String token) async {
    final t = token.trim();
    final user = await _apiFactory(t).user();
    await _tokens.write(t);
    _token = t;
    await _prefs.setString(_kLogin, user.login);
    await _prefs.setInt(_kUserId, user.id);
    await _prefs.setString(_kName, user.displayName);
    await _prefs.setString(_kLoginAt, DateTime.now().toIso8601String());
    if (!driveActive) _needsReauth = false;
    _tokenUnreadable = false;
    _error = null;
    notifyListeners();
    unawaited(_publishHandoff());
  }

  /// 로그아웃: 토큰과 연결 정보를 지운다. 로컬 메모 파일은 그대로 둔다.
  Future<void> logout() async {
    if (driveActive) {
      // 이미 Drive로 동기화 중이면 남은 GitHub 정보만 지운다.
      await _forgetGitHub();
      notifyListeners();
      return;
    }
    _autoTimer?.cancel();
    _pullTimer?.cancel();
    _retryTimer?.cancel();
    await _forgetGitHub();
    _error = null;
    _offline = false;
    _needsReauth = false;
    _tokenUnreadable = false;
    _remoteAhead = false;
    notifyListeners();
  }

  Future<void> _forgetGitHub() async {
    await _tokens.delete();
    _token = null;
    for (final k in [_kLogin, _kUserId, _kName, _kLoginAt, _kRepoName, _kRepoUrl, _kHandoff]) {
      await _prefs.remove(k);
    }
    _moved = null;
    _handoffError = null;
  }

  // ---- Google Drive ---------------------------------------------------------

  /// 브라우저로 Google에 로그인한다. 사용자가 그만두면 false.
  Future<bool> signInGoogle({
    required Future<void> Function(Uri url) openBrowser,
    required String donePage,
    Future<void>? cancelled,
  }) => _googleSignedIn(_drive!.auth.signIn(openBrowser: openBrowser, donePage: donePage, cancelled: cancelled));

  /// Android·iOS: 코드를 Google 페이지에 넣어 로그인한다. 사용자가 그만두면 false.
  Future<bool> signInGoogleWithCode({
    required void Function(GoogleDeviceCode code) showCode,
    Future<void>? cancelled,
    Future<void> Function()? wake,
  }) => _googleSignedIn(_drive!.auth.signInDevice(showCode: showCode, cancelled: cancelled, wake: wake));

  Future<bool> _googleSignedIn(Future<bool> signIn) async {
    if (!await signIn) return false;
    final d = _drive!;
    final DriveUser user;
    try {
      user = await d.engine.api.user();
    } catch (_) {
      if (!driveActive) await d.auth.signOut();
      rethrow;
    }
    await _prefs.setString(_kDriveEmail, user.email);
    _needsReauth = false;
    _tokenUnreadable = false;
    _error = null;
    notifyListeners();
    return true;
  }

  /// 로그인한 계정의 Drive를 연결하고 첫 동기화까지 한다. 로컬 메모는 그대로 두고 합친다.
  /// 예전 GitHub 저장소가 연결되어 있으면 [migrateToDrive]를 써야 한다.
  Future<void> connectDrive() async {
    if (canMigrate) throw StateError('use migrateToDrive');
    final r = await _serial(() => _drive!.engine.connect());
    if (!r.ok) {
      _applyResult(r, drive: true);
      notifyListeners();
      throw SyncException(r.error!, authFailed: r.authFailed, offline: r.offline, updateRequired: r.updateRequired);
    }
    await _activateDrive();
    await sync();
  }

  Future<void> _activateDrive() async {
    await _prefs.setBool(_kDriveActive, true);
    _remoteAhead = false;
    _offline = false;
    _needsReauth = false;
    _updateRequired = null;
    _error = null;
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(pullInterval, (_) => autoPull());
    notifyListeners();
  }

  /// 이 기기에서 Google 로그아웃. 로컬 메모와 Drive의 메모는 그대로 둔다.
  Future<void> logoutDrive() async {
    _autoTimer?.cancel();
    _pullTimer?.cancel();
    _retryTimer?.cancel();
    await _drive?.auth.signOut();
    await _prefs.remove(_kDriveEmail);
    await _prefs.remove(_kDriveActive);
    _error = null;
    _offline = false;
    _needsReauth = false;
    _tokenUnreadable = false;
    _remoteAhead = false;
    _updateRequired = null;
    _pending = 0;
    _unpushed = false;
    _pendingNotes = const {};
    notifyListeners();
  }

  /// GitHub 저장소의 메모를 Google Drive로 옮긴다.
  ///
  /// 1. GitHub와 마지막으로 동기화해 다른 기기의 변경까지 모은다.
  /// 2. Drive에 올린다(이미 다른 기기가 옮겼으면 합친다). 여기까지 끝나야 Drive로 전환한다.
  /// 3. 이 기기가 처음 옮긴 것이면 GitHub에 이전 표시를 남긴다 — 실패해도 메모는 이미 Drive에 있으므로
  ///    나중에 다시 시도한다.
  ///
  /// 도중에 실패하면 GitHub 연결이 그대로 남고, 다시 부르면 이어서 한다.
  /// [acceptOtherAccount]는 [WrongDriveAccountException]을 보고도 이 계정으로 계속할 때.
  Future<void> migrateToDrive({
    required bool archive,
    bool acceptOtherAccount = false,
    void Function(MigrationStep step)? onStep,
  }) async {
    final d = _drive!;
    if (!canMigrate || _syncing) return;
    _autoTimer?.cancel();
    _retryTimer?.cancel();
    _syncing = true;
    notifyListeners();
    try {
      await _serial(() async {
        onStep?.call(MigrationStep.github);
        final identity = _identity;
        SyncResult? git;
        if (_token != null && identity != null) {
          git = await _engine.sync(token: _token!, identity: identity, deviceLabel: deviceLabel);
          await _notes.reload(label: deviceLabel);
        }
        await _checkMoved();
        final marker = _moved;
        // 이미 옮겨진 저장소는 읽기 전용이거나 토큰이 없을 수 있다 — 그때는 로컬에 있는 것으로 충분하다.
        if (marker == null && (git == null || !git.ok)) {
          throw SyncException(
            git?.error ?? 'GitHub sign-in is required',
            authFailed: git?.authFailed ?? true,
            offline: git?.offline ?? false,
          );
        }
        if (marker != null && marker.format > kDataFormat) {
          throw SyncException('Update required', updateRequired: marker.appVersion);
        }

        onStep?.call(MigrationStep.upload);
        final legacy = _engine is LegacyRepo ? _engine as LegacyRepo : null;
        // 옮긴 계정에 있는 폴더인지 먼저 본다 — connect는 폴더가 없으면 새로 만든다.
        if (marker != null && !acceptOtherAccount && !await d.engine.canSeeFolder(marker.driveFolder)) {
          throw WrongDriveAccountException(marker.accountHint);
        }
        _throwIfFailed(await d.engine.connect());
        final base = marker?.baseCommit;
        if (base != null && await d.engine.rootId() == marker!.driveFolder) {
          // 옮긴 시점과 비교해야, 그 뒤 Drive에서 고친 메모가 이 기기의 옛 내용과 충돌로 보이지 않는다.
          final hashes = await legacy?.hashesAt(base);
          if (hashes != null) await d.engine.seedBase(hashes);
        }
        final head = await legacy?.remoteHead();
        final r = await d.engine.sync(deviceLabel: deviceLabel);
        if (r.integrated || r.conflictCopies > 0) await _notes.reload(label: deviceLabel);
        _throwIfFailed(r);
        _lastConflictCopies = r.conflictCopies;
        _lastSync = DateTime.now();

        if (marker == null) {
          await _prefs.setString(
            _kHandoff,
            jsonEncode({
              'repo': repoFullName,
              'archive': archive,
              'marker': MoveMarker(
                format: kDataFormat,
                appVersion: d.engine.appVersion,
                movedAt: DateTime.now(),
                device: deviceLabel,
                accountHint: MoveMarker.maskEmail(driveEmail ?? ''),
                driveFolder: (await d.engine.rootId())!,
                baseCommit: head,
              ).encode(),
            }),
          );
        }
        await _activateDrive();
        if (marker != null) await _forgetGitHub();
        // 예전 앱을 위한 안내 메모는 이 기기에서 더 필요 없다 (Drive에는 올라가지 않는다).
        try {
          await File('${d.engine.dir.path}/${MoveMarker.noticePath}').delete();
        } on FileSystemException {
          // 받은 적이 없다.
        }
      });
      onStep?.call(MigrationStep.mark);
      await _publishHandoff();
      if (_lastConflictCopies > 0) _emit(SyncEvent.conflictCopies(_lastConflictCopies));
    } finally {
      _syncing = false;
      notifyListeners();
    }
    await refreshPending();
  }

  void _throwIfFailed(SyncResult r) {
    if (r.ok) return;
    throw SyncException(r.error!, authFailed: r.authFailed, offline: r.offline, updateRequired: r.updateRequired);
  }

  Future<void> retryHandoff() => _publishHandoff();

  /// 남겨 둔 이전 표시를 GitHub에 올린다. 끝나면 GitHub 로그인 정보를 지운다.
  Future<void> _publishHandoff() async {
    final raw = _prefs.getString(_kHandoff);
    if (raw == null || _handingOff || !driveActive) return;
    final token = _token;
    if (token == null) {
      _handoffError = 'GitHub sign-in is required';
      notifyListeners();
      return;
    }
    _handingOff = true;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final repo = j['repo'] as String;
      final marker = MoveMarker.decode(j['marker'] as String)!;
      final api = _apiFactory(token);
      await api.putFile(repo, MoveMarker.noticePath, _oldAppNotice(marker).serialize(), message: 'notes2hub: moved to Google Drive (notice)');
      await api.putFile(repo, MoveMarker.path, marker.encode(), message: 'notes2hub: moved to Google Drive');
      if (j['archive'] == true) {
        try {
          await api.archive(repo);
        } on GitHubApiException catch (e) {
          // 권한이 없으면(남의 저장소 등) 되풀이해도 소용없다. 이전 표시는 남겼으므로 알리고 끝낸다.
          final code = e.statusCode ?? 0;
          if (code < 400 || code >= 500 || code == 429) rethrow;
          _emit(SyncEvent.failed('GitHub archive: ${e.message}'));
        }
      }
      if (!_disposed) await _forgetGitHub();
    } catch (e) {
      _handoffError = '$e';
    } finally {
      _handingOff = false;
      notifyListeners();
    }
  }

  /// 예전 버전 앱은 이전 표시를 모르므로 메모로 알린다: 북마크라 보드 맨 위에 보이고, 알람 시각이 이미 지나
  /// 받는 즉시 대화상자로 뜬다(v0.4 이후). 그 기기의 언어를 알 수 없어 두 언어로 쓴다.
  static Note _oldAppNotice(MoveMarker m) => Note(
    id: MoveMarker.noticeId,
    created: m.movedAt,
    updated: m.movedAt,
    bookmarked: true,
    remindAt: m.movedAt,
    body: '메모가 Google Drive로 옮겨졌습니다 — 앱을 업데이트하세요\n\n'
        '이 저장소(GitHub)로는 더 이상 동기화하지 않습니다. Notes2Hub를 최신 버전으로 업데이트하고 '
        'Google 계정(${m.accountHint})으로 로그인하면 이 기기의 메모도 이어서 옮겨집니다. '
        '그때까지 이 기기에서 저장한 메모는 지워지지 않고 함께 옮겨집니다.\n\n'
        '**Your notes have moved to Google Drive — please update the app.**\n\n'
        'This GitHub repository is no longer synced. Update Notes2Hub to the latest version and sign in with your '
        'Google account (${m.accountHint}). Notes saved on this device in the meantime are kept and moved too.\n\n'
        'https://github.com/jejezz/notes2hub-flutter/releases/latest\n',
  );

  /// 마지막으로 가져온 GitHub 상태에 이전 표시가 있는지 본다.
  Future<void> _checkMoved() async {
    final e = _engine;
    if (driveActive || repoUrl == null || e is! LegacyRepo) return;
    try {
      final m = MoveMarker.decode(await (e as LegacyRepo).remoteFile(MoveMarker.path));
      if (m == null || _moved != null) return;
      _moved = m;
      _autoTimer?.cancel();
      _retryTimer?.cancel();
      notifyListeners();
    } catch (_) {
      // 저장소를 못 읽으면 표시가 없는 것으로 본다. 다음 동기화 뒤에 다시 확인한다.
    }
  }

  // ---- GitHub (예전 저장소) ---------------------------------------------------

  Future<List<GitHubRepo>> listRepos() => _apiFactory(_token!).repos();

  Future<GitHubRepo> createRepo(String name, {String? description}) =>
      _apiFactory(_token!).createRepo(name, description: description);

  /// 새 PC에서 로그인했을 때 바로 제안할 저장소들 — Notes2Hub 표식이 붙은 것.
  Future<List<GitHubRepo>> listNotesRepos() async => [for (final r in await listRepos()) if (r.isNotesRepo) r];

  /// 로그인 직후 고를 필요가 없는 경우의 자동 연결: Notes2Hub 표식이 붙은 **비공개** 저장소가
  /// 정확히 하나면 그것을 연결하고 돌려준다. 후보가 없거나 여럿이거나 공개 저장소면 null —
  /// 사용자가 직접 고른다. 목록을 못 받아도 null (직접 고르는 화면에서 오류가 드러난다).
  Future<GitHubRepo?> connectSuggestedRepo() async {
    final List<GitHubRepo> found;
    try {
      found = await listNotesRepos();
    } catch (_) {
      return null;
    }
    if (found.length != 1 || !found.single.isPrivate) return null;
    await connectRepo(found.single);
    return found.single;
  }

  /// 저장소를 연결하고 첫 동기화까지 한다. 실패하면 [SyncException].
  Future<void> connectRepo(GitHubRepo repo) async {
    final r = await _engine.connect(remoteUrl: repo.cloneUrl, token: _token!);
    if (!r.ok) throw SyncException(r.error!, authFailed: r.authFailed, offline: r.offline);
    _moved = null;
    await _prefs.setString(_kRepoName, repo.fullName);
    await _prefs.setString(_kRepoUrl, repo.cloneUrl);
    // 다음에 다른 PC에서 로그인하면 이 저장소를 바로 제안하도록 표식을 붙인다. 실패해도 연결은 유효하다.
    unawaited(() async {
      try {
        await _apiFactory(_token!).ensureNotesTopic(repo.fullName);
      } catch (_) {}
    }());
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(pullInterval, (_) => autoPull());
    await _notes.reload(label: deviceLabel);
    // 이미 Drive로 옮긴 저장소면 여기에 올리지 않고 바로 옮기라고 안내한다.
    await _checkMoved();
    notifyListeners();
    await sync();
  }

  Future<void> disconnectRepo() async {
    _autoTimer?.cancel();
    _pullTimer?.cancel();
    _retryTimer?.cancel();
    await _prefs.remove(_kRepoName);
    await _prefs.remove(_kRepoUrl);
    _moved = null;
    _remoteAhead = false;
    _pending = 0;
    _unpushed = false;
    _pendingNotes = const {};
    notifyListeners();
  }

  Future<void> setAutoSync(bool value) async {
    await _prefs.setBool(_kAutoSync, value);
    if (!value) {
      _autoTimer?.cancel();
      _retryTimer?.cancel();
    }
    if (value && connected && hasPendingWork) _scheduleAutoSync();
    notifyListeners();
  }

  // ---- 동기화 ---------------------------------------------------------------

  void _onLocalChange() {
    _pendingTimer?.cancel();
    _pendingTimer = Timer(const Duration(milliseconds: 300), refreshPending);
    if (connected && autoSync) _scheduleAutoSync();
  }

  /// 저장이 이어지는 동안은 타이머를 계속 다시 시작한다 — 마지막 저장 30초 뒤에 한 번.
  void _scheduleAutoSync() {
    _autoTimer?.cancel();
    _autoTimer = Timer(autoSyncDelay, () => unawaited(sync()));
  }

  /// git 작업끼리 겹치면 index 잠금 충돌이 나므로 하나씩 차례로 실행한다.
  Future<T> _serial<T>(Future<T> Function() job) {
    final run = _tail.then((_) => job());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> refreshPending() async {
    if (!connected) return;
    try {
      final st = await _serial(_active.status);
      if (st.changed != _pending || st.unpushed != _unpushed || !setEquals(st.pendingNotes, _pendingNotes)) {
        _pending = st.changed;
        _unpushed = st.unpushed;
        _pendingNotes = st.pendingNotes;
        notifyListeners();
      }
    } catch (_) {
      // 개수를 못 세어도 동기화 자체는 막지 않는다.
    }
  }

  /// 메모의 과거 버전들 (동기화로 커밋된 시점들). 다른 git 작업과 겹치지 않게 차례로 실행한다.
  /// Drive로 옮긴 뒤에는 이 기기에 남아 있는 예전 git 기록도 이어서 보여준다.
  Future<List<NoteVersion>> history(String noteId) => _serial(() async {
    if (!driveActive || _drive == null) return _engine.history(noteId);
    final now = [
      for (final v in await _drive.engine.history(noteId))
        NoteVersion(sha: '$_driveVersion${v.sha}', time: v.time, message: v.message),
    ];
    try {
      return [...now, ...await _engine.history(noteId)];
    } catch (_) {
      return now;
    }
  });

  Future<String?> versionContent(String sha, String noteId) => _serial(
    () => sha.startsWith(_driveVersion)
        ? _drive!.engine.versionContent(sha.substring(_driveVersion.length), noteId)
        : _engine.versionContent(sha, noteId),
  );

  static const _driveVersion = 'drive:';

  /// 커밋 → 가져오기(병합) → 푸시. 이미 진행 중이면 무시한다.
  Future<void> sync() async {
    final identity = _identity;
    if (!connected || _syncing || migrationRequired) return;
    if (identity == null && !driveActive) return;
    _autoTimer?.cancel();
    _retryTimer?.cancel();
    _syncing = true;
    _lastConflictCopies = 0;
    notifyListeners();
    try {
      final drive = driveActive;
      final r = await _serial(
        () => drive
            ? _drive!.engine.sync(deviceLabel: deviceLabel)
            : _engine.sync(token: _token!, identity: identity!, deviceLabel: deviceLabel),
      );
      _applyResult(r, drive: drive);
      // 이전된 저장소는 읽기 전용이라 push가 거절된다 — 오류 대신 옮기라고 안내한다.
      if (!drive) await _checkMoved();
      if (r.ok) {
        _lastSync = DateTime.now();
        _remoteAhead = false;
        _lastConflictCopies = r.conflictCopies;
        _retryStep = 0;
      }
      if (r.integrated || r.conflictCopies > 0) await _notes.reload(label: deviceLabel);
      if (!r.ok && !r.offline && !migrationRequired && r.updateRequired == null) _emit(SyncEvent.failed(r.error!));
      if (r.ok && r.conflictCopies > 0) _emit(SyncEvent.conflictCopies(r.conflictCopies));
      _syncing = false;
      await refreshPending();
      _planFollowUp(r);
      if (drive && r.ok) unawaited(_publishHandoff());
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  /// 자동 모드의 뒷정리: 실패하면 간격을 늘려 가며 다시 시도하고(오프라인 → 복귀 시 자동으로 올라감),
  /// 동기화하는 사이에 또 저장했다면 한 번 더 예약한다. 로그인이 거절된 경우는 사용자가 해결해야 한다.
  void _planFollowUp(SyncResult r) {
    if (!autoSync || _disposed || migrationRequired) return;
    if (!r.ok) {
      if (r.authFailed || r.updateRequired != null) return;
      final delay = retryDelays[_retryStep.clamp(0, retryDelays.length - 1)];
      _retryStep++;
      _retryTimer?.cancel();
      _retryTimer = Timer(delay, () => unawaited(sync()));
    } else if (hasPendingWork) {
      _scheduleAutoSync();
    }
  }

  /// 앱 시작·창 복귀·주기: 저장된 변경이 없을 때만 원격 변경을 가져온다.
  Future<void> autoPull() async {
    if (!connected || _syncing || migrationRequired) return;
    final drive = driveActive;
    final r = await _serial(() => drive ? _drive!.engine.pull() : _engine.pull(token: _token!));
    _applyResult(r, drive: drive);
    if (!drive) await _checkMoved();
    if (r.ok) {
      _remoteAhead = r.needsSync;
      if (r.integrated) await _notes.reload(label: deviceLabel);
    }
    notifyListeners();
    // 네트워크가 되는 것을 확인했으니, 못 올린 변경이 남아 있으면 자동 모드에서 바로 올린다.
    if (r.ok && autoSync && !_syncing && !migrationRequired) {
      await refreshPending();
      if (hasPendingWork) unawaited(sync());
    }
  }

  void _applyResult(SyncResult r, {bool drive = false}) {
    _updateRequired = r.updateRequired;
    _offline = r.offline;
    // 다시 로그인하라는 안내는 [_diagnoseAuth]가 토큰을 확인한 뒤에만 띄운다.
    if (!r.authFailed) _needsReauth = false;
    _error = r.ok ? null : r.error;
    if (!r.authFailed) return;
    if (drive) {
      _needsReauth = true; // 갱신 토큰을 Google이 거절했다
    } else {
      unawaited(_diagnoseAuth());
    }
  }

  bool _diagnosing = false;

  /// 인증 실패 원인을 가른다: GET /user가 401이면 GitHub가 토큰을 폐기한 것(다른 기기 로그인·10개 한도·승인 철회 등),
  /// 성공하면 토큰은 유효하고 git 접근만 거절된 것. 토큰 값은 남기지 않고 로그인 후 경과 일수만 덧붙인다.
  Future<void> _diagnoseAuth() async {
    final token = _token;
    if (token == null || _diagnosing) return;
    _diagnosing = true;
    try {
      final at = DateTime.tryParse(_prefs.getString(_kLoginAt) ?? '');
      final age = at == null ? 'login time unknown' : 'signed in ${DateTime.now().difference(at).inDays} day(s) ago';
      String verdict;
      var rejected = false;
      try {
        await _apiFactory(token).user();
        verdict = 'Token is still valid (GET /user ok); only git access was refused';
      } on GitHubApiException catch (e) {
        rejected = e.unauthorized;
        verdict = e.unauthorized ? 'GitHub revoked this token (GET /user 401)' : 'Could not verify token: ${e.message}';
      }
      final note = '$verdict; $age';
      debugPrint('[auth] $note');
      // 확인하는 사이 다시 로그인했거나 동기화에 성공했으면 옛 결과를 덮어쓰지 않는다.
      if (!_disposed && token == _token && _error != null) {
        _needsReauth = rejected;
        _error = '${_error ?? ''}\n$note';
        notifyListeners();
      }
    } finally {
      _diagnosing = false;
    }
  }
}

/// 동기화 결과 중 사용자에게 알릴 것 (스낵바).
class SyncEvent {
  const SyncEvent.failed(this.message)
      : conflictCopies = 0,
        failed = true;
  const SyncEvent.conflictCopies(this.conflictCopies)
      : message = null,
        failed = false;

  final bool failed;
  final String? message;
  final int conflictCopies;
}

class SyncException implements Exception {
  const SyncException(this.message, {this.authFailed = false, this.offline = false, this.updateRequired});

  final String message;
  final bool authFailed;
  final bool offline;
  final String? updateRequired;

  @override
  String toString() => message;
}
