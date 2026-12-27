import 'package:shared_preferences/shared_preferences.dart';

/// Whether this install is still to be invited to our Telegram channel: once.
class ChannelInviteRecord {
  ChannelInviteRecord(this._prefs);

  static const _shownKey = 'channel_invite_shown';

  final SharedPreferences _prefs;

  bool get isDue => !(_prefs.getBool(_shownKey) ?? false);

  Future<void> markShown() => _prefs.setBool(_shownKey, true);
}
