import 'package:shared_preferences/shared_preferences.dart';

/// Whether this install is still to be invited to our Telegram channel:
/// once, and not on the first day it connects.
class ChannelInviteRecord {
  ChannelInviteRecord(this._prefs);

  static const _firstDayKey = 'channel_invite_first_day';
  static const _shownKey = 'channel_invite_shown';

  final SharedPreferences _prefs;

  /// With a connection at [now], which starts the count when it is the first.
  Future<bool> isDue(DateTime now) async {
    if (_prefs.getBool(_shownKey) ?? false) return false;
    final today = now.toIso8601String().substring(0, 10);
    final firstDay = _prefs.getString(_firstDayKey);
    if (firstDay == null) await _prefs.setString(_firstDayKey, today);
    return firstDay != null && firstDay != today;
  }

  Future<void> markShown() => _prefs.setBool(_shownKey, true);
}
