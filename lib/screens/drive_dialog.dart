import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../drive/google_auth.dart';
import '../l10n/app_localizations.dart';
import '../platform_kind.dart';
import '../sync/sync_service.dart';
import '../theme/app_theme.dart';
import 'login_dialog.dart';

/// Google에 로그인하고 Drive를 연결한다. 연결까지 끝나면 true.
Future<bool?> showDriveConnectDialog(BuildContext context, SyncService sync) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DriveDialog(sync: sync, migrate: false),
);

/// 예전 GitHub 저장소의 메모를 Google Drive로 옮긴다. 끝나면 true.
Future<bool?> showDriveMigrationDialog(BuildContext context, SyncService sync) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DriveDialog(sync: sync, migrate: true),
);

enum _Phase { intro, signIn, working }

class _DriveDialog extends StatefulWidget {
  const _DriveDialog({required this.sync, required this.migrate});

  final SyncService sync;
  final bool migrate;

  @override
  State<_DriveDialog> createState() => _DriveDialogState();
}

class _DriveDialogState extends State<_DriveDialog> with WidgetsBindingObserver {
  late _Phase _phase = _Phase.intro;
  MigrationStep _step = MigrationStep.github;
  bool? _archive; // null = 아직 확인 중
  Completer<void> _cancel = Completer<void>();
  Completer<void> _wake = Completer<void>();
  Uri? _url;
  String? _code; // Android·iOS에서 Google 페이지에 넣을 코드
  String? _error;
  bool _wrongAccount = false;
  bool _needsGitHub = false;

  SyncService get sync => widget.sync;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!widget.migrate) {
      unawaited(_run());
    } else if (sync.moved == null) {
      unawaited(
        sync.repoIsNotesOnly().then((v) {
          if (mounted) setState(() => _archive = v);
        }),
      );
    }
  }

  // 브라우저에서 승인하고 돌아오면 바로 확인한다 (iOS는 앱이 뒤에 있는 동안 대기가 멈춘다).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _wake.complete();
      _wake = Completer<void>();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!_cancel.isCompleted) _cancel.complete();
    super.dispose();
  }

  Future<void> _openBrowser(Uri url) async {
    if (mounted) setState(() => _url = url);
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<bool> _signIn() async {
    setState(() {
      _phase = _Phase.signIn;
      _url = null;
      _code = null;
    });
    _cancel = Completer<void>();
    if (isMobilePlatform) {
      return sync.signInGoogleWithCode(showCode: _showCode, cancelled: _cancel.future, wake: () => _wake.future);
    }
    return sync.signInGoogle(
      openBrowser: _openBrowser,
      donePage: AppLocalizations.of(context).driveSignInDonePage,
      cancelled: _cancel.future,
    );
  }

  void _showCode(GoogleDeviceCode code) {
    if (!mounted) return;
    setState(() {
      _code = code.userCode;
      _url = code.verificationUrl;
    });
    // 코드를 볼 틈 없이 브라우저가 덮이지 않도록: 복사만 하고 브라우저는 사용자가 연다.
    unawaited(_copyCode());
  }

  Future<void> _copyCode() => Clipboard.setData(ClipboardData(text: _code!));

  Future<void> _run({bool otherAccount = false, bool acceptAccount = false}) async {
    await Future<void>.value(); // initState에서 불려도 context를 쓸 수 있게
    if (!mounted) return;
    setState(() {
      _error = null;
      _wrongAccount = false;
      _needsGitHub = false;
    });
    try {
      // 옮길 때는 이미 로그인되어 있으면 그대로 쓰고, 연결할 때는 늘 계정을 고르게 한다.
      if (!widget.migrate || otherAccount || !sync.driveSignedIn || sync.needsReauth) {
        if (!await _signIn()) {
          if (!mounted) return;
          if (!widget.migrate) return Navigator.pop(context, false);
          return setState(() => _phase = _Phase.intro);
        }
      }
      if (!mounted) return;
      setState(() => _phase = _Phase.working);
      if (widget.migrate) {
        await sync.migrateToDrive(
          archive: _archive ?? false,
          acceptOtherAccount: acceptAccount,
          onStep: (s) {
            if (mounted) setState(() => _step = s);
          },
        );
      } else {
        await sync.connectDrive();
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _phase = _Phase.intro;
        _wrongAccount = e is WrongDriveAccountException;
        _needsGitHub = widget.migrate && e is SyncException && e.authFailed && _step == MigrationStep.github;
        _error = switch (e) {
          WrongDriveAccountException() => l10n.driveWrongAccount(e.expected),
          SyncException(updateRequired: final v?) => l10n.syncUpdateRequiredDetail(v),
          _ when _needsGitHub => l10n.driveNeedsGitHub,
          _ => l10n.driveFailed('$e'),
        };
      });
    }
  }

  Future<void> _gitHubLogin() async {
    if (await showLoginDialog(context, sync) == true && mounted) await _run();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final moved = sync.moved;
    return AlertDialog(
      title: Text(widget.migrate ? l10n.driveMigrateTitle : l10n.driveConnectTitle),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...switch (_phase) {
                _Phase.signIn => [
                  if (!isMobilePlatform)
                    Text(l10n.driveSignInHint, style: theme.textTheme.bodyMedium)
                  else if (_code case final code?) ...[
                    Text(l10n.loginDeviceStepMobile, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: FittedBox(fit: BoxFit.scaleDown, child: SelectableText(code, style: theme.textTheme.headlineMedium)),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: OutlinedButton(
                        onPressed: () async {
                          await _copyCode();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.loginCodeCopied)));
                          }
                        },
                        child: Text(l10n.loginCopyCode),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.driveScopeHint, style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.lg),
                  _Progress(l10n.loginWaiting),
                ],
                _Phase.working => [
                  if (!widget.migrate || _step == MigrationStep.upload)
                    ValueListenableBuilder(
                      valueListenable: sync.driveProgress,
                      builder: (_, p, _) => _Progress(p == null ? l10n.driveStepUpload : l10n.driveStepUploadCount(p.$1, p.$2)),
                    )
                  else
                    _Progress(_step == MigrationStep.github ? l10n.driveStepGitHub : l10n.driveStepMark),
                ],
                _Phase.intro when widget.migrate => [
                  Text(
                    moved == null ? l10n.driveMigrateBody : l10n.driveMigrateRequiredBody(moved.device, moved.accountHint),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (moved == null) ...[
                    const SizedBox(height: AppSpacing.md),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _archive ?? false,
                      onChanged: _archive == null ? null : (v) => setState(() => _archive = v),
                      title: Text(l10n.driveArchive),
                      subtitle: Text(l10n.driveArchiveHint, style: theme.textTheme.bodySmall),
                    ),
                  ],
                ],
                _Phase.intro => const <Widget>[],
              },
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                SelectableText(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: switch (_phase) {
        _Phase.signIn => [
          if (!isMobilePlatform)
            TextButton(onPressed: _url == null ? null : () => _openBrowser(_url!), child: Text(l10n.driveReopenBrowser)),
          TextButton(
            onPressed: () {
              if (!_cancel.isCompleted) _cancel.complete();
            },
            child: Text(l10n.commonCancel),
          ),
          if (isMobilePlatform)
            FilledButton(onPressed: _url == null ? null : () => _openBrowser(_url!), child: Text(l10n.loginOpenBrowser)),
        ],
        // 올리는 도중에는 닫지 않는다.
        _Phase.working => const <Widget>[],
        _Phase.intro => [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(widget.migrate ? l10n.driveLater : l10n.commonClose),
          ),
          if (_wrongAccount) ...[
            TextButton(onPressed: () => _run(acceptAccount: true), child: Text(l10n.driveUseThisAccount)),
            FilledButton(onPressed: () => _run(otherAccount: true), child: Text(l10n.driveOtherAccount)),
          ] else if (_needsGitHub)
            FilledButton(onPressed: _gitHubLogin, child: Text(l10n.settingsLoginBrowser))
          else
            FilledButton(
              onPressed: _run,
              child: Text(_error != null ? l10n.loginRetry : l10n.driveMigrateStart),
            ),
        ],
      },
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
      const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
    ],
  );
}
