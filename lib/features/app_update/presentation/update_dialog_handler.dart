import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog.dart';
import 'package:defyx_vpn/features/app_update/domain/update_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateDialogHandler {
  static const _lastReminderKey = 'update_reminder_shown_at';
  static bool _busy = false;
  static bool _remindedThisLaunch = false;

  @visibleForTesting
  static void startNewLaunch() => _remindedThisLaunch = false;

  static Future<void> checkAndShowUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate,
  ) async {
    if (_busy || !context.mounted) return;
    _busy = true;
    try {
      final check = await checkForUpdate();
      if (!context.mounted) return;

      switch (check.prompt) {
        case UpdatePrompt.required:
          await CustomUpdateDialog.showUpdateDialog(
            context,
            updateType: UpdateType.required,
          );
        case UpdatePrompt.recommended:
          if (!_remindedThisLaunch) {
            _remindedThisLaunch = true;
            await _showOptional(context, check);
          }
        case UpdatePrompt.available:
          if (await _claimReminder() && context.mounted) {
            await _showOptional(context, check);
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

  static Future<void> _showOptional(BuildContext context, UpdateCheck check) =>
      CustomUpdateDialog.showUpdateDialog(
        context,
        updateType: UpdateType.optional,
        features: check.changeLog ?? const [],
      );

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
