import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Insights history in SharedPreferences on the device. Each save keeps
/// only the last two weeks; [clear] removes it all.
class UsageHistoryStore {
  UsageHistoryStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const String key = 'insights_history';

  /// How far the history holds the connection that is still on; kept only
  /// while connected.
  static const String countedKey = 'insights_counted_until';

  final DateTime Function() _now;

  Future<InsightsHistory> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return const InsightsHistory();
    try {
      return InsightsHistory.fromJson(jsonDecode(raw)).pruned(_now());
    } catch (e) {
      AppLog.error('Insights history unreadable: $e');
      return const InsightsHistory();
    }
  }

  Future<void> update(InsightsHistory Function(InsightsHistory) change) async {
    final next = change(await load()).pruned(_now());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(next.toJson()));
  }

  Future<DateTime?> loadCountedUntil() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(countedKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveCountedUntil(DateTime? until) async {
    final prefs = await SharedPreferences.getInstance();
    if (until == null) {
      await prefs.remove(countedKey);
    } else {
      await prefs.setInt(countedKey, until.millisecondsSinceEpoch);
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
