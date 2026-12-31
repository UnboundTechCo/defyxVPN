import 'dart:math' show max;

import 'package:defyx_vpn/features/insights/domain/day_usage.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';

/// What the device keeps for the Insights screen: the last [keepDays] days'
/// protected time and data. Everything older is dropped.
class InsightsHistory {
  const InsightsHistory({this.days = const []});

  static const int keepDays = 14;

  /// Oldest first.
  final List<DayUsage> days;

  /// Adds the time from [start] to [end], split at midnight, for [method]
  /// and [exit] when they are known.
  InsightsHistory addProtected(
    DateTime start,
    DateTime end, {
    String method = '',
    String exit = '',
  }) {
    var history = this;
    var from = start;
    while (from.isBefore(end)) {
      final next = DateTime(from.year, from.month, from.day + 1);
      final until = next.isBefore(end) ? next : end;
      final seconds = until.difference(from).inSeconds;
      history = history._updateDay(
        from,
        (d) => d.addProtected(seconds, method: method, exit: exit),
      );
      from = until;
    }
    return history;
  }

  /// Adds what the core's [runs] carried beyond [counted], their sums that
  /// are in here already: of an ended run on the day it ended, of the running
  /// one on [now]'s.
  InsightsHistory addData(
    List<DataUse> runs, {
    required List<DataUse> counted,
    required DateTime now,
  }) {
    var history = this;
    for (final run in runs) {
      final before = counted.where((c) => c.since == run.since).firstOrNull;
      final apps = max(0, run.apps - (before?.apps ?? 0));
      final own = max(0, (run.ownDown ?? 0) - (before?.ownDown ?? 0));
      if (apps + own == 0) continue;
      history = history._updateDay(
        run.until ?? now,
        (d) => d.addData(apps: apps, own: own),
      );
    }
    return history;
  }

  /// Only what falls in the last [keepDays] days before [now].
  InsightsHistory pruned(DateTime now) {
    final oldest = DayUsage.keyOf(
      DateTime(now.year, now.month, now.day - (keepDays - 1)),
    );
    return InsightsHistory(
      days: days.where((d) => d.day.compareTo(oldest) >= 0).toList(),
    );
  }

  InsightsHistory _updateDay(DateTime at, DayUsage Function(DayUsage) change) {
    final key = DayUsage.keyOf(at);
    final index = days.indexWhere((d) => d.day == key);
    final updated = [...days];
    if (index < 0) {
      updated
        ..add(change(DayUsage(day: key)))
        ..sort((a, b) => a.day.compareTo(b.day));
    } else {
      updated[index] = change(days[index]);
    }
    return InsightsHistory(days: updated);
  }

  Map<String, Object> toJson() => {
    'v': 2,
    'days': [for (final d in days) d.toJson()],
  };

  /// Reads both versions; the first one's attempts and speed tests drop.
  static InsightsHistory fromJson(Object? json) {
    if (json is! Map) return const InsightsHistory();
    final raw = json['days'];
    return InsightsHistory(
      days: raw is List
          ? raw.map(DayUsage.fromJson).whereType<DayUsage>().toList()
          : const [],
    );
  }
}
