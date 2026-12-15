import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which version of the privacy notice this install accepted.
abstract final class PrivacyNoticeRecord {
  /// Raised when the notice says something new: installs that accepted an
  /// earlier one see it again, once (MainScreen). 2: the anonymous daily
  /// user count (privacyNoticeUsageCount). 3: usage statistics are on by
  /// default, turned off in Settings.
  static const version = 3;
  static const versionKey = 'privacy_notice_version';

  /// Whether this install accepted the current notice.
  static Future<bool> hasAcceptedCurrent() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(versionKey) ?? 0) >= version;
  }

  static Future<void> markAccepted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(versionKey, version);
    } catch (e) {
      AppLog.error('Failed to store the privacy notice version: $e');
    }
  }
}
