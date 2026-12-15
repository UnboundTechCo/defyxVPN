import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';

/// Today's count, before it goes out.
@immutable
class DueCount {
  const DueCount({
    required this.day,
    required this.week,
    required this.month,
    required this.firstWeek,
    required this.firstMonth,
    required this.newInstall,
  });

  final String day;
  final String week;
  final String month;
  final bool firstWeek;
  final bool firstMonth;
  final bool newInstall;

  /// Before it goes out, so it goes out at most once.
  Future<void> save(SharedPreferences prefs) async {
    await prefs.setString(UsageCount.dayKey, day);
    await prefs.setString(UsageCount.weekKey, week);
    await prefs.setString(UsageCount.monthKey, month);
    if (newInstall) await prefs.setString(UsageCount.installKey, 'counted');
  }
}
