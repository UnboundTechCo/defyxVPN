import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The connection sessions of the last two weeks, in SharedPreferences on
/// the device. Older ones are dropped on each save.
class UsageHistoryStore {
  UsageHistoryStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const String key = 'insights_sessions';
  static const int maxSessions = 1000;

  final DateTime Function() _now;

  Future<List<UsageSession>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return [];
      return list.map(UsageSession.fromJson).whereType<UsageSession>().toList();
    } catch (e) {
      AppLog.error('Insights history unreadable: $e');
      return [];
    }
  }

  Future<void> add(UsageSession session) async {
    final cutoff = _now().subtract(
      const Duration(days: InsightsSummary.dayCount + 1),
    );
    final sessions = [
      ...(await load()).where((s) => s.start.isAfter(cutoff)),
      session,
    ];
    final kept = sessions.length > maxSessions
        ? sessions.sublist(sessions.length - maxSessions)
        : sessions;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode([for (final s in kept) s.toJson()]));
  }
}
