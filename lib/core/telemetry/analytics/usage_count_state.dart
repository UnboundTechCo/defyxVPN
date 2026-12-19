import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';

/// What the last counts were, from SharedPreferences.
@immutable
class UsageCountState {
  const UsageCountState({this.day, this.week, this.month, this.install});

  factory UsageCountState.from(SharedPreferences prefs) => UsageCountState(
    day: prefs.getString(UsageCount.dayKey),
    week: prefs.getString(UsageCount.weekKey),
    month: prefs.getString(UsageCount.monthKey),
    install: prefs.getString(UsageCount.installKey),
  );

  final String? day;
  final String? week;
  final String? month;
  final String? install;
}
