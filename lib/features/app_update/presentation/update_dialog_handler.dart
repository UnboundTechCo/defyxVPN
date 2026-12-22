import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater_for_build.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_install_toasts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog.dart';
import 'package:defyx_vpn/features/app_update/domain/update_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateDialogHandler {
  static const _lastReminderKey = 'update_reminder_shown_at';
  static bool _busy = false;
  static bool _remindedThisLaunch = false;
  static bool _offeredRestartThisLaunch = false;
  static AppUpdater Function() _updaterFor = appUpdaterForThisBuild;

  @visibleForTesting
  static void startNewLaunch({AppUpdater Function()? updater}) {
    _remindedThisLaunch = false;
    _offeredRestartThisLaunch = false;
    _updaterFor = updater ?? appUpdaterForThisBuild;
  }

  static Future<void> checkAndShowUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate,
  ) async {
    if (_busy || !context.mounted) return;
    _busy = true;
    try {
      final updater = _updaterFor();
      final check = await checkForUpdate();
      if (!context.mounted) return;

      switch (check.prompt) {
        case UpdatePrompt.required:
          await CustomUpdateDialog.showUpdateDialog(
            context,
            updateType: UpdateType.required,
            onUpdate: () => updater.start(required: true),
          );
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

  /// When an earlier download waits for a restart, offers it (once per
  /// launch) instead of asking to update again.
  static Future<bool> _offerDownloaded(
    BuildContext context,
    AppUpdater updater,
  ) async {
    if (!await updater.hasDownloadedUpdate()) return false;
    if (!_offeredRestartThisLaunch && context.mounted) {
      _offeredRestartThisLaunch = true;
      UpdateInstallToasts.offerRestart(AppLocalizations.of(context), updater);
    }
    return true;
  }

  static Future<void> _showOptional(
    BuildContext context,
    UpdateCheck check,
    AppUpdater updater,
  ) async {
    final l10n = AppLocalizations.of(context);
    final accepted = await CustomUpdateDialog.showUpdateDialog(
      context,
      updateType: UpdateType.optional,
      onUpdate: () => Navigator.of(context, rootNavigator: true).pop(true),
      features: check.changeLog ?? const [],
    );
    if (accepted == true) {
      await UpdateInstallToasts.downloadThenOffer(l10n, updater);
    }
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
