import 'package:shared_preferences/shared_preferences.dart';

/// Keeps how long the VPN has been connected across app restarts.
class ConnectionTimeStore {
  const ConnectionTimeStore();

  static const String connectionStartTimeKey = 'connection_start_time';
  static const String lastSecondsCountKey = 'last_seconds_count';
  static const String isConnectedKey = 'is_connected';

  /// The saved connected seconds, or null when the VPN wasn't connected.
  Future<int?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isConnected = prefs.getBool(isConnectedKey) ?? false;
    if (!isConnected) return null;

    var seconds = 0;
    if (prefs.containsKey(lastSecondsCountKey)) {
      seconds = prefs.getInt(lastSecondsCountKey) ?? 0;
    } else if (prefs.containsKey(connectionStartTimeKey)) {
      final startTimeMs = prefs.getInt(connectionStartTimeKey) ?? 0;
      if (startTimeMs > 0) {
        final currentTimeMs = DateTime.now().millisecondsSinceEpoch;
        seconds = ((currentTimeMs - startTimeMs) / 1000).floor();
      }
    }
    return seconds;
  }

  /// Saves [seconds] while connected, or marks the VPN disconnected.
  Future<void> save(int seconds, {bool isConnected = true}) async {
    final prefs = await SharedPreferences.getInstance();

    if (isConnected) {
      if (!prefs.containsKey(connectionStartTimeKey)) {
        final currentTimeMs = DateTime.now().millisecondsSinceEpoch;
        final startTimeMs = currentTimeMs - (seconds * 1000);
        await prefs.setInt(connectionStartTimeKey, startTimeMs);
      }
      await prefs.setInt(lastSecondsCountKey, seconds);
      await prefs.setBool(isConnectedKey, true);
    } else {
      await prefs.remove(connectionStartTimeKey);
      await prefs.setBool(isConnectedKey, false);
    }
  }

  /// Forgets the connected time.
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(connectionStartTimeKey);
    await prefs.remove(lastSecondsCountKey);
    await prefs.setBool(isConnectedKey, false);
  }
}
