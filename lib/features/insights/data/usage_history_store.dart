import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Insights history in SharedPreferences on the device. Each save keeps
/// only the last two weeks; [clear] removes it all.
class UsageHistoryStore {
  UsageHistoryStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const String key = 'insights_history';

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

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
