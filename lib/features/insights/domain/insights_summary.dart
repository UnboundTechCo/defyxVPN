import 'package:defyx_vpn/features/insights/domain/day_usage.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/protocol_name.dart';
import 'package:defyx_vpn/features/insights/domain/traffic.dart';

/// One row of a "top" list: a method or a country and the time protected
/// through it. A null [name] stands for all the rest together ("Other").
typedef UsageShare = ({String? name, Duration time});

/// Bytes that went through Defyx: what the apps received and sent, and what
/// Defyx needed for itself, at least.
typedef UsedData = ({int apps, int own});

/// What the Insights screen shows from an [InsightsHistory].
class InsightsSummary {
  const InsightsSummary({
    required this.days,
    required this.daily,
    required this.protocols,
    required this.locations,
    required this.week,
    this.data = (apps: 0, own: 0),
  });

  static const int dayCount = InsightsHistory.keepDays;

  static const int weekDays = 7;

  /// The most rows a top list shows; past it, the last row sums the rest.
  static const int shareRows = 5;

  /// Midnight of each day, oldest first; the last is today.
  final List<DateTime> days;

  /// Time protected on each of [days].
  final List<Duration> daily;

  /// Connection methods by time protected, most first; those [protocolName]
  /// names the same (all Premium plans) are one.
  final List<UsageShare> protocols;

  /// Exit countries by time protected, most first.
  final List<UsageShare> locations;

  /// What the apps sent and received on each of the last [weekDays] days,
  /// oldest first; the last is today.
  final List<({DateTime day, Traffic traffic})> week;

  /// The data of all [days] together.
  final UsedData data;

  Duration get protectedTotal => daily.fold(Duration.zero, (a, b) => a + b);

  bool get hasActivity => protectedTotal > Duration.zero;

  factory InsightsSummary.from(InsightsHistory history, DateTime now) {
    final days = [
      for (var i = dayCount - 1; i >= 0; i--)
        DateTime(now.year, now.month, now.day - i),
    ];
    final byKey = {for (final d in history.days) d.day: d};
    final recent = [
      for (final day in days) byKey[DayUsage.keyOf(day)] ?? DayUsage(day: ''),
    ];
    return InsightsSummary(
      days: days,
      daily: [for (final d in recent) Duration(seconds: d.protectedSeconds)],
      protocols: _top([
        for (final d in recent) d.methods,
      ], nameOf: protocolName),
      locations: _top([for (final d in recent) d.exits]),
      week: [
        for (var i = dayCount - weekDays; i < dayCount; i++)
          (
            day: days[i],
            traffic: (up: recent[i].appsUp, down: recent[i].appsDown),
          ),
      ],
      data: (
        apps: recent.fold(0, (sum, d) => sum + d.appsBytes),
        own: recent.fold(0, (sum, d) => sum + d.ownBytes),
      ),
    );
  }

  static List<UsageShare> _top(
    List<Map<String, int>> perDay, {
    String Function(String key)? nameOf,
  }) {
    final totals = <String, int>{};
    for (final day in perDay) {
      for (final MapEntry(:key, :value) in day.entries) {
        final name = nameOf?.call(key) ?? key;
        totals[name] = (totals[name] ?? 0) + value;
      }
    }
    final sorted = totals.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) {
        final byTime = b.value.compareTo(a.value);
        return byTime != 0 ? byTime : a.key.compareTo(b.key);
      });
    UsageShare share(String? name, int seconds) =>
        (name: name, time: Duration(seconds: seconds));
    if (sorted.length <= shareRows) {
      return [for (final e in sorted) share(e.key, e.value)];
    }
    final rest = sorted.skip(shareRows - 1).fold<int>(0, (n, e) => n + e.value);
    return [
      for (final e in sorted.take(shareRows - 1)) share(e.key, e.value),
      share(null, rest),
    ];
  }
}
