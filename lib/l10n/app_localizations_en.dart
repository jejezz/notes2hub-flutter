// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutTooltip => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version (build $build)';
  }

  @override
  String get aboutOpenSourceLicenses => 'Open Source Licenses';

  @override
  String get aboutRepository => 'GitHub';

  @override
  String get commonClose => 'Close';

  @override
  String aboutMenuItem(String appName) {
    return 'About $appName';
  }

  @override
  String get themeMenuTooltip => 'Theme';

  @override
  String get themeSystem => 'Follow System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageMenuTooltip => 'Language';

  @override
  String get languageSystem => 'System / 시스템 설정 따르기';

  @override
  String get languageSystemShort => 'System';

  @override
  String get aboutTagline =>
      'Markdown notes synced through your own Google Drive';

  @override
  String get aboutDescription =>
      'Notes are plain Markdown files synced to your own Google Drive, so you can continue on any device. No extra server or subscription.';

  @override
  String get homeEmptyTitle => 'No notes yet';

  @override
  String get homeEmptyAction => 'New note';

  @override
  String get notesSearchHint => 'Search notes';

  @override
  String get noteNew => 'New note';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get notesNoResults => 'No matching notes';

  @override
  String get noteSelectHint => 'Select a note or create a new one';

  @override
  String get noteSave => 'Save';

  @override
  String get noteSaved => 'Saved';

  @override
  String get noteUnsaved => 'Unsaved';

  @override
  String get noteRevert => 'Discard changes';

  @override
  String get noteDelete => 'Delete';

  @override
  String get noteDeleteTitle => 'Delete this note?';

  @override
  String noteDeleteBody(String title) {
    return 'Unsaved changes to \'$title\' will be lost and the note moved to the trash.';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonCopy => 'Copy';

  @override
  String get noteEditTab => 'Edit';

  @override
  String get notePreviewTab => 'Preview';

  @override
  String get noteBodyHint => 'Write in Markdown';

  @override
  String noteSaveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String noteLoadFailed(String error) {
    return 'Could not load notes: $error';
  }

  @override
  String get syncTooltip => 'Sync';

  @override
  String get syncNotConnected => 'Connect GitHub';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncDone => 'Synced';

  @override
  String syncDoneAgo(String time) {
    return 'Synced · $time';
  }

  @override
  String syncPending(int count) {
    return '$count waiting to sync';
  }

  @override
  String get syncOffline => 'Offline';

  @override
  String get syncError => 'Sync error';

  @override
  String get syncReauth => 'Sign in again';

  @override
  String get syncTokenUnreadable => 'Can’t read saved sign-in — retry';

  @override
  String get syncRemoteAhead => 'New changes on remote';

  @override
  String syncConflictCopies(int count) {
    return 'Kept $count conflicting note(s) as “conflict” copies';
  }

  @override
  String syncFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsMode => 'Mode';

  @override
  String get settingsModeSystem => 'System';

  @override
  String get settingsPalette => 'Color scheme';

  @override
  String get settingsPaletteSaturn => 'Saturn';

  @override
  String get settingsPaletteTeal => 'Teal';

  @override
  String get settingsPaletteAmber => 'Amber';

  @override
  String get settingsPaletteRose => 'Rose';

  @override
  String get settingsPaletteSlate => 'Slate';

  @override
  String get settingsPaletteHighContrast => 'High contrast';

  @override
  String get settingsAccount => 'GitHub account';

  @override
  String settingsSignedInAs(String login) {
    return 'Signed in as $login';
  }

  @override
  String get settingsSignedOut => 'Not signed in';

  @override
  String get settingsTokenUnreadable =>
      'Couldn’t read the saved sign-in from this device’s secure storage. Press the sync button to try again.';

  @override
  String get settingsLoginBrowser => 'Sign in with GitHub';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get settingsRepo => 'Notes repository';

  @override
  String get settingsNoRepo => 'No repository connected';

  @override
  String get settingsRepoConnect => 'Connect repository';

  @override
  String get settingsRepoChange => 'Change';

  @override
  String get settingsSyncMode => 'Sync mode';

  @override
  String get settingsSyncManual => 'Manual';

  @override
  String get settingsSyncAuto => 'Automatic (after 30 s)';

  @override
  String get settingsSyncHint =>
      'Pulling happens automatically at launch, when the window regains focus, and every 5 minutes. Pushing follows the setting above.';

  @override
  String get settingsSyncHintMobile =>
      'Pulling happens automatically at launch, when you return to the app, and every 5 minutes while it is open. Pushing follows the setting above.';

  @override
  String get loginTitle => 'Sign in to GitHub';

  @override
  String get loginTabBrowser => 'Browser';

  @override
  String get loginTabToken => 'Token';

  @override
  String get loginDeviceStep =>
      'Enter the code below in your browser and approve';

  @override
  String get loginDeviceStepMobile =>
      'The code is copied. Tap Open browser, paste it there (long-press the field) and approve. Then come back to this app.';

  @override
  String get loginCodeCopied => 'Code copied';

  @override
  String get loginOpenBrowser => 'Open browser';

  @override
  String get loginCopyCode => 'Copy code';

  @override
  String get loginWaiting => 'Waiting for approval…';

  @override
  String get loginDeviceUnavailable =>
      'This build has no GitHub app registered (Client ID), so browser sign-in is unavailable. Use a token instead.';

  @override
  String get loginStart => 'Start sign-in';

  @override
  String get loginTokenLabel => 'Personal access token';

  @override
  String get loginTokenHelp =>
      'A token with the repo scope is required. It is stored only in the OS secure storage.';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String loginFailed(String error) {
    return 'Could not sign in: $error';
  }

  @override
  String get repoTitle => 'Connect notes repository';

  @override
  String get repoCreateTitle => 'Create a new private repository';

  @override
  String get repoNameLabel => 'Repository name';

  @override
  String get repoCreate => 'Create';

  @override
  String get repoExisting => 'Choose an existing repository';

  @override
  String get repoSearch => 'Search repositories';

  @override
  String get repoPublic => 'Public';

  @override
  String get repoPrivate => 'Private';

  @override
  String get repoPublicConfirmTitle => 'This repository is public';

  @override
  String repoPublicConfirmBody(String name) {
    return '“$name” is public — anyone can read your notes. Connect anyway?';
  }

  @override
  String get repoConnect => 'Connect';

  @override
  String repoAutoConnected(String name) {
    return 'Connected to $name';
  }

  @override
  String get repoConnecting => 'Connecting…';

  @override
  String get repoNoMatch => 'No matching repositories';

  @override
  String repoLoadFailed(String error) {
    return 'Could not load repositories: $error';
  }

  @override
  String repoConnectFailed(String error) {
    return 'Could not connect the repository: $error';
  }

  @override
  String get settingsTooltip => 'Settings';

  @override
  String syncUnsavedSkipped(int count) {
    return '$count unsaved note(s) were not included in the sync';
  }

  @override
  String get syncUnpushed => 'Changes not uploaded yet';

  @override
  String get imageAdd => 'Add image';

  @override
  String get imageProcessing => 'Adding image…';

  @override
  String imageProcessingCount(int done, int total) {
    return 'Adding images… $done / $total';
  }

  @override
  String get imageProcessingHint =>
      'Large photos are reduced to under 1 MB — this can take a moment.';

  @override
  String get shareTooltip => 'Share';

  @override
  String get shareTitle => 'Share this note';

  @override
  String get shareFull => 'Share in full';

  @override
  String get shareFullHint =>
      'Email and most apps — all the text and every image. Some messengers (KakaoTalk) keep only the images';

  @override
  String get shareTextOnly => 'Text only';

  @override
  String get shareTextOnlyHint =>
      'KakaoTalk and other messengers — all the text, no images';

  @override
  String get shareSms => 'For text messages';

  @override
  String shareSmsHint(int max) {
    return 'First $max characters and the first image only';
  }

  @override
  String get shareCopy => 'Copy text';

  @override
  String get shareCopyHint => 'Copy the text to the clipboard (without images)';

  @override
  String get shareCopied => 'Copied to the clipboard';

  @override
  String shareFailed(String error) {
    return 'Could not share: $error';
  }

  @override
  String get shareNothing => 'There is nothing to share yet';

  @override
  String get imageDropHere => 'Drop to add images';

  @override
  String get imageBroken => 'Image not found';

  @override
  String imageConverted(String name, String before, String after) {
    return '$name: over 1 MB, reduced to JPEG ($before → $after)';
  }

  @override
  String imageStillLarge(String name, String size) {
    return '$name: reduced as far as possible but still over 1 MB ($size)';
  }

  @override
  String imageAnimatedTooLarge(String name) {
    return '$name: animated images can\'t be reduced, so files over 1 MB were not added';
  }

  @override
  String imageUnsupported(String name) {
    return '$name: unsupported or unreadable image';
  }

  @override
  String imageFailed(String name, String error) {
    return '$name: could not add the image: $error';
  }

  @override
  String get boardCaptureSend => 'Save quick note';

  @override
  String get formatBold => 'Bold';

  @override
  String get formatItalic => 'Italic';

  @override
  String get formatHeading => 'Heading';

  @override
  String get formatList => 'List';

  @override
  String get formatChecklist => 'Checklist';

  @override
  String get formatQuote => 'Quote';

  @override
  String get formatLink => 'Link';

  @override
  String get imageTakePhoto => 'Take photo';

  @override
  String get imageFromGallery => 'Photo library';

  @override
  String get boardCaptureHint => 'Write something and press Enter';

  @override
  String get boardToday => 'Today';

  @override
  String get boardYesterday => 'Yesterday';

  @override
  String get boardThisWeek => 'This week';

  @override
  String get boardEarlier => 'Earlier';

  @override
  String get boardBookmarks => 'Bookmarks';

  @override
  String get noteBookmarkAdd => 'Bookmark';

  @override
  String get noteBookmarkRemove => 'Remove bookmark';

  @override
  String get chipSynced => 'Synced';

  @override
  String get chipPending => 'Waiting to sync';

  @override
  String get chipConflict => 'Conflict copy';

  @override
  String get editorBack => 'Back to board';

  @override
  String get boardEmptyHint => 'Type in the box above, or create a new note.';

  @override
  String get loginAdvancedToken => 'Sign in with a token (advanced)';

  @override
  String get loginBrowserFirst =>
      'Approve with your GitHub account in the browser — no token to create or keep.';

  @override
  String get loginRetry => 'Try again';

  @override
  String get repoSuggested => 'Notes2Hub repositories';

  @override
  String get repoSuggestedHint =>
      'Repositories Notes2Hub has used on this account. Connect one to continue with your notes from another PC.';

  @override
  String get repoUseThis => 'Connect this repository';

  @override
  String get windowTooltip => 'Window layout';

  @override
  String get windowDockLeft => 'Dock to the left edge';

  @override
  String get windowDockRight => 'Dock to the right edge';

  @override
  String get windowUndock => 'Restore size';

  @override
  String get moreTooltip => 'More';

  @override
  String get settingsWindow => 'Window';

  @override
  String get settingsWindowDock => 'Dock to screen edge';

  @override
  String get settingsDockNone => 'Off';

  @override
  String get settingsDockLeft => 'Left';

  @override
  String get settingsDockRight => 'Right';

  @override
  String get settingsAutoExpand => 'Widen the window while editing';

  @override
  String get settingsAutoExpandHint =>
      'When the window is docked to a screen edge, opening a note widens it, and returning to the board restores the docked width.';

  @override
  String noteMovedToTrash(String title) {
    return 'Moved \'$title\' to the trash';
  }

  @override
  String get commonUndo => 'Undo';

  @override
  String get trashTooltip => 'Trash';

  @override
  String get trashEmpty => 'The trash is empty';

  @override
  String get trashHint =>
      'Notes in the trash are deleted for good after 30 days.';

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashPurge => 'Delete forever';

  @override
  String trashPurgeConfirm(String title) {
    return 'Delete \'$title\' forever? This can\'t be undone.';
  }

  @override
  String get trashEmptyAll => 'Empty trash';

  @override
  String trashEmptyAllConfirm(int count) {
    return 'Delete all $count notes in the trash forever? This can\'t be undone.';
  }

  @override
  String trashDeletedAt(String date) {
    return 'Deleted $date';
  }

  @override
  String get historyTooltip => 'Version history';

  @override
  String get historyTitle => 'Version history';

  @override
  String get historyHint =>
      'Each sync records the note as it was. Changes that are only saved don\'t appear yet.';

  @override
  String get historyEmpty =>
      'No history yet. Versions build up as you sync this note.';

  @override
  String historyLoadFailed(String error) {
    return 'Could not load history: $error';
  }

  @override
  String get historyRestore => 'Restore this version';

  @override
  String get historyRestored =>
      'Loaded the earlier version into the editor. Save to keep it.';

  @override
  String get historyNoSuchVersion => 'Couldn\'t find that version.';

  @override
  String get formatStrike => 'Strikethrough';

  @override
  String get formatCode => 'Inline code';

  @override
  String get formatCodeBlock => 'Code block';

  @override
  String get formatNumbered => 'Numbered list';

  @override
  String get formatTable => 'Table';

  @override
  String get formatRule => 'Divider';

  @override
  String get formatTidy =>
      'Tidy Markdown (fix line breaks and lists in pasted text)';

  @override
  String get formatNoteLink => 'Link to a note';

  @override
  String get noteLinkPickerTitle => 'Note to link';

  @override
  String get noteLinkSearchHint => 'Search titles';

  @override
  String get noteLinkNone => 'No notes to link';

  @override
  String get backlinksLabel => 'Linked from';

  @override
  String linksFixed(int count) {
    return 'Title changed — updated links in $count notes';
  }

  @override
  String get quickCaptureTitle => 'Quick note';

  @override
  String get quickCaptureHint => 'Enter to save, Shift+Enter for a new line';

  @override
  String settingsQuickCapture(String keys) {
    return 'Quick note shortcut ($keys)';
  }

  @override
  String get settingsQuickCaptureHint =>
      'Press it from any app to jot a note right away. Works only while the app is running.';

  @override
  String get settingsQuickCaptureTaken =>
      'Another app already uses this shortcut, so it couldn\'t be registered.';

  @override
  String get settingsKeepRunning =>
      'Keep running in the background after closing the window';

  @override
  String get settingsKeepRunningHint =>
      'The close button only hides the window and the shortcut keeps working. Quit with ⌘Q. Click the Dock icon to bring the window back.';

  @override
  String get updateCheckMenuItem => 'Check for Updates';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateAvailableTitle => 'A new version is available';

  @override
  String updateAvailableBody(String appName, String current, String latest) {
    return '$appName $latest is available. You have $current.';
  }

  @override
  String get updateReleaseNotes => 'What\'s new';

  @override
  String updateMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more',
      one: 'and 1 more',
    );
    return '$_temp0';
  }

  @override
  String get updateViewReleaseNotes => 'Release notes';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';

  @override
  String get updateSkipVersion => 'Skip this version';

  @override
  String get updateDownloading => 'Downloading…';

  @override
  String get updateVerifying => 'Verifying the file…';

  @override
  String updateDownloadProgress(String received, String total) {
    return '$received / $total';
  }

  @override
  String get updateCancel => 'Cancel';

  @override
  String get updateFailedTitle => 'Couldn\'t update';

  @override
  String get updateCheckFailedTitle => 'Couldn\'t check for updates';

  @override
  String get updateErrorNetwork =>
      'Couldn\'t reach the update server. Check your internet connection and try again.';

  @override
  String get updateErrorChecksum =>
      'The downloaded file didn\'t pass verification, so it was not installed. Please try again later.';

  @override
  String get updateErrorInstall => 'Couldn\'t start the installation.';

  @override
  String get updateErrorGeneric =>
      'The update server sent an unexpected response. Please try again later.';

  @override
  String get updateUpToDateTitle => 'You\'re up to date';

  @override
  String updateUpToDateBody(String version) {
    return 'You\'re using version $version.';
  }

  @override
  String get updateUnavailableTitle => 'Install it manually';

  @override
  String updateUnavailableBody(String latest) {
    return 'Version $latest is available, but the app can\'t install it automatically. Please download it from the release page.';
  }

  @override
  String get updateOpenReleasePage => 'Open release page';

  @override
  String get updateBrowserDownloadTitle => 'Downloading in your browser';

  @override
  String updateBrowserDownloadBody(String appName) {
    return 'Your browser is downloading the new version. Open the DMG and drag $appName to the Applications folder. If it\'s running, quit it first and replace the old copy.';
  }

  @override
  String get updateMacosOpenedTitle => 'The installer window is open';

  @override
  String updateMacosOpenedBody(String appName) {
    return 'In the window that opened, drag $appName to the Applications folder. If it\'s running, quit it first and replace the old copy.';
  }

  @override
  String get updateAndroidOpenedTitle => 'The install screen is open';

  @override
  String updateAndroidOpenedBody(String appName) {
    return 'Tap Update on the install screen. $appName closes while it is being installed.';
  }

  @override
  String get updateAndroidPermissionTitle => 'Permission needed to install';

  @override
  String updateAndroidPermissionBody(String appName) {
    return 'In the settings screen that opened, allow $appName to install apps, then come back and tap Continue.';
  }

  @override
  String get updateContinueInstall => 'Continue';

  @override
  String get updateWindowsInstallTitle => 'The installer is open';

  @override
  String updateWindowsInstallBody(String appName) {
    return '$appName must quit before it can be updated. Follow the installer\'s instructions.';
  }

  @override
  String updateQuitApp(String appName) {
    return 'Quit $appName';
  }

  @override
  String get updateLinuxInstallTitle => 'Ready to install';

  @override
  String updateLinuxInstallBody(String appName) {
    return '$appName will quit and install the update, then start again automatically.';
  }

  @override
  String get updateQuitAndInstall => 'Quit and install';

  @override
  String get reminderTitle => 'Reminder';

  @override
  String get reminderTooltip => 'Reminder';

  @override
  String get reminderSet => 'Set reminder';

  @override
  String get reminderClear => 'Turn off';

  @override
  String get reminderPast => 'Pick a time in the future';

  @override
  String get reminderDone => 'Done';

  @override
  String get reminderSnooze => 'In 10 min';

  @override
  String get reminderOpen => 'Open note';

  @override
  String get syncNotConnectedDrive => 'Connect Google Drive';

  @override
  String get syncMoved => 'Move to Google Drive';

  @override
  String get syncMovedDetail =>
      'Your notes were moved to Google Drive on another device. Click to move this device too.';

  @override
  String get syncUpdateRequired => 'Update required';

  @override
  String syncUpdateRequiredDetail(String version) {
    return 'The synced data uses a newer format written by Notes2Hub $version. Sync is paused to protect your notes. Please update the app.';
  }

  @override
  String get settingsDrive => 'Google Drive';

  @override
  String get settingsDriveLogin => 'Sign in with Google';

  @override
  String get settingsDriveMigrate => 'Move to Google Drive';

  @override
  String get settingsDriveMigrateHint =>
      'Notes currently sync through GitHub. Move to Google Drive to continue on every device just by signing in.';

  @override
  String settingsDriveSignedIn(String email) {
    return 'Syncing with the Google Drive of $email';
  }

  @override
  String get settingsDriveSignedOut =>
      'Sign in to sync notes through the Notes2Hub folder in your Google Drive';

  @override
  String get driveUnavailable =>
      'This build has no Google sign-in configuration, so Google Drive is unavailable.';

  @override
  String get driveConnectTitle => 'Connect Google Drive';

  @override
  String get driveSignInHint =>
      'Choose your Google account in the browser and approve. This continues automatically.';

  @override
  String get driveScopeHint =>
      'Notes2Hub can only see the files it creates, never the rest of your Drive.';

  @override
  String get driveSignInDonePage =>
      'Signed in. Close this window and return to Notes2Hub.';

  @override
  String get driveReopenBrowser => 'Reopen browser';

  @override
  String get driveMigrateTitle => 'Move to Google Drive';

  @override
  String get driveMigrateBody =>
      'All notes and images in your GitHub repository are copied to Google Drive. Nothing on this device or in the GitHub history is deleted.\n\nAfterwards GitHub is no longer used for syncing. On other devices, update the app and sign in with the same Google account.';

  @override
  String driveMigrateRequiredBody(String device, String account) {
    return 'Your notes were moved to Google Drive on another device ($device). Syncing through GitHub has stopped.\n\nSign in with the same Google account ($account) to continue. Changes that exist only on this device are merged in.';
  }

  @override
  String get driveArchive => 'Make the GitHub repository read-only (archive)';

  @override
  String get driveArchiveHint =>
      'Stops devices that have not been updated from uploading to GitHub. You can undo this in the GitHub settings. Turn it off if you use the repository for anything else.';

  @override
  String get driveMigrateStart => 'Sign in and move';

  @override
  String get driveLater => 'Later';

  @override
  String get driveStepGitHub => 'Getting the latest notes from GitHub…';

  @override
  String get driveStepUpload => 'Syncing with Google Drive…';

  @override
  String driveStepUploadCount(int done, int total) {
    return 'Syncing with Google Drive… $done/$total';
  }

  @override
  String get driveStepMark => 'Marking the GitHub repository as moved…';

  @override
  String get driveMigrated => 'Your notes are now on Google Drive';

  @override
  String driveFailed(String error) {
    return 'Could not finish: $error\nYour notes are untouched. Try again to continue.';
  }

  @override
  String get driveNeedsGitHub =>
      'The latest notes must be fetched from GitHub first, but the GitHub sign-in has expired.';

  @override
  String driveWrongAccount(String account) {
    return 'The notes moved by your other device are not in this Google account. Sign in as $account.';
  }

  @override
  String get driveOtherAccount => 'Use another account';

  @override
  String get driveUseThisAccount => 'Continue with this account';

  @override
  String driveHandoffPending(String error) {
    return 'Your notes are on Google Drive, but the GitHub repository is not marked as moved yet, so other devices cannot tell. This is retried automatically. $error';
  }

  @override
  String get driveHandoffSkip => 'Skip and disconnect GitHub';
}
