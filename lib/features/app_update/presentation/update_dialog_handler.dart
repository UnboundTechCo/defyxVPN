import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater_for_build.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_install_toasts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog.dart';
import 'package:defyx_vpn/features/app_update/domain/update_type.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateDialogHandler {
  static const _lastReminderKey = 'update_reminder_shown_at';
  static bool _busy = false;
  static bool _remindedThisLaunch = false;
  static bool _offeredRestartThisLaunch = false;

  /// One per launch, so a download and its progress outlive a check.
  static AppUpdater? _updater;
  static AppUpdater Function()? _testUpdater;
  static Future<void> Function()? _beforeInstall;

  @visibleForTesting
  static void startNewLaunch({AppUpdater Function()? updater}) {
    _remindedThisLaunch = false;
    _offeredRestartThisLaunch = false;
    _testUpdater = updater;
    _updater = null;
  }

  /// [beforeInstall] runs before a desktop installer replaces the app.
  static Future<void> checkAndShowUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate, {
    Future<void> Function()? beforeInstall,
  }) async {
    if (_busy || !context.mounted) return;
    _busy = true;
    _beforeInstall = beforeInstall;
    try {
      final updater = _updater ??= _newUpdater(context);
      final check = await checkForUpdate();
      if (!context.mounted) return;

      switch (check.prompt) {
        case UpdatePrompt.required:
          await _showDialog(context, check, updater, UpdateType.required);
        case UpdatePrompt.recommended:
          if (await _offerDownloaded(context, updater)) break;
          if (!_remindedThisLaunch && context.mounted) {
            _remindedThisLaunch = true;
            await _showOptional(context, check, updater);
          }
        case UpdatePrompt.available:
          if (await _offerDownloaded(context, updater)) break;
          if (await _claimReminder() && context.mounted) {
            await _showOptional(context, check, updater);
          }
        case UpdatePrompt.none:
          break;
      }
    } catch (e) {
      AppLog.error('Error checking for updates: $e');
    } finally {
      _busy = false;
    }
  }

  static AppUpdater _newUpdater(BuildContext context) =>
      _testUpdater?.call() ??
      appUpdaterForThisBuild(
        storage: ProviderScope.containerOf(
          context,
          listen: false,
        ).read(secureStorageProvider),
        beforeInstall: () async => _beforeInstall?.call(),
      );

  /// When an earlier download waits for a restart, offers it (once per
  /// launch) instead of asking to update again.
  static Future<bool> _offerDownloaded(
    BuildContext context,
    AppUpdater updater,
  ) async {
    if (!await updater.hasDownloadedUpdate()) return false;
    if (!_offeredRestartThisLaunch && context.mounted) {
      _offeredRestartThisLaunch = true;
      UpdateInstallToasts.offerRestart(
        AppLocalizations.of(context),
        updater,
        onNotInstalled: _offerAgain,
      );
    }
    return true;
  }

  static void _offerAgain() => _offeredRestartThisLaunch = false;

  static Future<void> _showOptional(
    BuildContext context,
    UpdateCheck check,
    AppUpdater updater,
  ) async {
    final l10n = AppLocalizations.of(context);
    final accepted = await _showDialog(
      context,
      check,
      updater,
      UpdateType.optional,
    );
    if (accepted == true) {
      await UpdateInstallToasts.downloadThenOffer(
        l10n,
        updater,
        onNotInstalled: _offerAgain,
      );
    }
  }

  /// A required update starts from the dialog, which stays; an optional
  /// one closes it and downloads in the background ([_showOptional]).
  static Future<bool?> _showDialog(
    BuildContext context,
    UpdateCheck check,
    AppUpdater updater,
    UpdateType type,
  ) async {
    final downloadBytes = await updater.downloadSize();
    if (!context.mounted) return null;
    return CustomUpdateDialog.showUpdateDialog(
      context,
      updateType: type,
      onUpdate: type == UpdateType.required
          ? () => updater.start(required: true)
          : () => Navigator.of(context, rootNavigator: true).pop(true),
      progress: updater.progress,
      downloadBytes: downloadBytes,
      features: type == UpdateType.optional
          ? check.changeLog ?? const []
          : null,
    );
  }

  static Future<bool> _claimReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final lastShownMillis = prefs.getInt(_lastReminderKey);
    final now = DateTime.now();
    final lastShown = lastShownMillis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastShownMillis);
    if (!isUpdateReminderDue(lastShown, now)) return false;
    await prefs.setInt(_lastReminderKey, now.millisecondsSinceEpoch);
    return true;
  }
}
