import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/domain/copy_warning_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tells the user of a repackaged copy of the app that it isn't the original
/// and where to get that. Copies may connect: that keeps them in the daily
/// count (UsageCount), so the admin panel shows how many people use each.
///
/// The flowline can turn the warning off (`"unofficial": false` in its
/// `forceUpdate` map, see FlowlineSaver), in case a key of ours is missing
/// from the official ones.
class CopyWarning {
  CopyWarning(this._storage, this._ui, {this.now = DateTime.now});

  static const _daysKey = 'copy_warning_days';
  static const _lastDayKey = 'copy_warning_last_day';
  static const _warnedAtKey = 'copy_warning_shown_at';

  final ISecureStorage _storage;
  final VpnUiPort _ui;
  final DateTime Function() now;

  /// After a connect. Never throws.
  Future<void> show() async {
    if (AppIntegrity.isOfficial) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final time = now();
      final schedule = _saved(prefs).connected(time);
      await _save(prefs, schedule);
      if (!schedule.isDue(time) || await _isOff()) return;

      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await _save(prefs, schedule.warned(time));
      if (!context.mounted) return;
      await _ui.showUnofficialCopy(context, blocked: false);
    } catch (e) {
      AppLog.error('Copy warning failed: $e');
    }
  }

  Future<bool> _isOff() async {
    final saved = await _storage.readMap(apiVersionParametersKey);
    return saved[copyWarningOffField] == true;
  }

  static CopyWarningSchedule _saved(SharedPreferences prefs) {
    final warnedAt = prefs.getInt(_warnedAtKey);
    return CopyWarningSchedule(
      days: prefs.getInt(_daysKey) ?? 0,
      lastDay: prefs.getString(_lastDayKey),
      warnedAt: warnedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(warnedAt),
    );
  }

  static Future<void> _save(
    SharedPreferences prefs,
    CopyWarningSchedule schedule,
  ) async {
    await prefs.setInt(_daysKey, schedule.days);
    await prefs.setString(_lastDayKey, schedule.lastDay!);
    final warnedAt = schedule.warnedAt;
    if (warnedAt != null) {
      await prefs.setInt(_warnedAtKey, warnedAt.millisecondsSinceEpoch);
    }
  }
}
