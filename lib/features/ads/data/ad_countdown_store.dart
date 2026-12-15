import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// When the running ad countdown started, in SharedPreferences. Failures
/// are logged, never thrown.
class AdCountdownStore {
  const AdCountdownStore();

  static const String startKey = 'ad_countdown_start_time';

  /// Clears a countdown left from the previous session: a countdown only
  /// starts when the VPN connects (handled by the strategies).
  Future<void> clearLeftover() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getInt(startKey) != null) {
        AppLog.debug('Clearing persisted countdown from previous session');
        await clear();
      }
    } catch (e) {
      AppLog.error('Error loading persisted countdown: $e');
    }
  }

  Future<void> saveStart(DateTime at) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(startKey, at.millisecondsSinceEpoch);
      AppLog.debug('Saved countdown start time');
    } catch (e) {
      AppLog.error('Error saving countdown start time: $e');
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(startKey);
      AppLog.debug('Cleared persisted countdown');
    } catch (e) {
      AppLog.error('Error clearing countdown: $e');
    }
  }
}
