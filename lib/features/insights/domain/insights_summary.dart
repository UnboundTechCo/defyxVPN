import 'package:defyx_vpn/features/insights/domain/day_usage.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';

/// A connection method's record: how often it was tried and connected.
typedef MethodScore = ({String name, int attempts, int successes});

/// What the Insights screen shows from an [InsightsHistory].
class InsightsSummary {
  const InsightsSummary({
    required this.days,
    required this.daily,
    required this.attempts,
    required this.successes,
    required this.typicalConnectTime,
    required this.methods,
    required this.speeds,
  });

  static const int dayCount = InsightsHistory.keepDays;
  static const int methodCount = 4;

  /// Midnight of each day, oldest first; the last is today.
  final List<DateTime> days;

  /// Time protected on each of [days].
  final List<Duration> daily;
  final int attempts;
  final int successes;

  /// The average time a successful connect took; null with none.
  final Duration? typicalConnectTime;

  /// The methods that connected most, best first.
  final List<MethodScore> methods;

  /// The latest speed tests, newest first.
  final List<SpeedRecord> speeds;

  Duration get protectedTotal => daily.fold(Duration.zero, (a, b) => a + b);

  bool get hasActivity => protectedTotal > Duration.zero || attempts > 0;

  factory InsightsSummary.from(InsightsHistory history, DateTime now) {
    final days = [
      for (var i = dayCount - 1; i >= 0; i--)
        DateTime(now.year, now.month, now.day - i),
    ];
    final byKey = {for (final d in history.days) d.day: d};
    final recent = [
      for (final day in days) byKey[DayUsage.keyOf(day)] ?? DayUsage(day: ''),
    ];
    final successes = recent.fold<int>(0, (n, d) => n + d.successes);
    final connectSeconds = recent.fold<int>(0, (n, d) => n + d.connectSeconds);
    final recentKeys = days.map(DayUsage.keyOf).toSet();
    return InsightsSummary(
      days: days,
      daily: [for (final d in recent) Duration(seconds: d.protectedSeconds)],
      attempts: recent.fold<int>(0, (n, d) => n + d.attempts),
      successes: successes,
      typicalConnectTime: successes == 0
          ? null
          : Duration(seconds: (connectSeconds / successes).round()),
      methods: _methods(recent),
      speeds: history.speeds
          .where((s) => recentKeys.contains(s.day))
          .toList()
          .reversed
          .toList(),
    );
  }

  static List<MethodScore> _methods(List<DayUsage> days) {
    final totals = <String, List<int>>{};
    for (final day in days) {
      for (final MapEntry(:key, :value) in day.methods.entries) {
        final sum = totals.putIfAbsent(key, () => [0, 0]);
        sum[0] += value[0];
        sum[1] += value[1];
      }
    }
    final scores =
        [
          for (final MapEntry(:key, :value) in totals.entries)
            (name: key, attempts: value[0], successes: value[1]),
        ]..sort((a, b) {
          final bySuccesses = b.successes.compareTo(a.successes);
          return bySuccesses != 0
              ? bySuccesses
              : a.attempts.compareTo(b.attempts);
        });
    return scores.take(methodCount).toList();
  }
}
