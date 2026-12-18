import 'package:defyx_vpn/features/insights/domain/usage_session.dart';

/// One row of a top list: a name and its share of the time, 0 to 1.
typedef ShareEntry = ({String name, double share});

/// What the Insights screen shows from the sessions of the last [days] days.
class InsightsSummary {
  const InsightsSummary({
    required this.days,
    required this.daily,
    required this.topProtocols,
    required this.topLocations,
  });

  static const int dayCount = 14;
  static const int topCount = 4;

  /// The empty name: a top list's "other" row.
  static const String other = '';

  /// Midnight of each day, oldest first; the last is today.
  final List<DateTime> days;

  /// Time connected on each of [days].
  final List<Duration> daily;
  final List<ShareEntry> topProtocols;
  final List<ShareEntry> topLocations;

  bool get isEmpty => daily.every((d) => d == Duration.zero);

  factory InsightsSummary.from(List<UsageSession> sessions, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (var i = dayCount - 1; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    final daily = List<Duration>.filled(dayCount, Duration.zero);
    final recent = <UsageSession>[];
    for (final session in sessions) {
      final counted = _addByDay(session, days, daily);
      if (counted) recent.add(session);
    }
    return InsightsSummary(
      days: days,
      daily: daily,
      topProtocols: _top(recent, (s) => s.protocol),
      topLocations: _top(recent, (s) => s.location),
    );
  }

  /// Adds [session]'s time to [daily], split at midnight. False when none
  /// of it falls in [days].
  static bool _addByDay(
    UsageSession session,
    List<DateTime> days,
    List<Duration> daily,
  ) {
    var from = session.start;
    final end = session.start.add(session.duration);
    var counted = false;
    while (from.isBefore(end)) {
      final day = DateTime(from.year, from.month, from.day);
      final next = DateTime(day.year, day.month, day.day + 1);
      final until = next.isBefore(end) ? next : end;
      final index = days.indexOf(day);
      if (index >= 0) {
        daily[index] += until.difference(from);
        counted = true;
      }
      from = until;
    }
    return counted;
  }

  /// The [topCount] names with the most time, then [other] with the rest.
  static List<ShareEntry> _top(
    List<UsageSession> sessions,
    String Function(UsageSession) nameOf,
  ) {
    final seconds = <String, int>{};
    var total = 0;
    for (final session in sessions) {
      final s = session.duration.inSeconds;
      seconds.update(nameOf(session), (v) => v + s, ifAbsent: () => s);
      total += s;
    }
    if (total == 0) return const [];
    final named = seconds.entries.where((e) => e.key != other).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = named.take(topCount).toList();
    final rest = total - top.fold<int>(0, (sum, e) => sum + e.value);
    return [
      for (final e in top) (name: e.key, share: e.value / total),
      if (rest > 0) (name: other, share: rest / total),
    ];
  }
}
