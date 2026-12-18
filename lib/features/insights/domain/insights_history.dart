import 'package:defyx_vpn/features/insights/domain/day_usage.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';

/// What the device keeps for the Insights screen: the last [keepDays] days'
/// totals and the latest speed tests. Everything older is dropped.
class InsightsHistory {
  const InsightsHistory({this.days = const [], this.speeds = const []});

  static const int keepDays = 7;
  static const int keepSpeeds = 5;

  /// Oldest first.
  final List<DayUsage> days;

  /// Oldest first.
  final List<SpeedRecord> speeds;

  /// Adds the time from [start] to [end], split at midnight.
  InsightsHistory addProtected(DateTime start, DateTime end) {
    var history = this;
    var from = start;
    while (from.isBefore(end)) {
      final next = DateTime(from.year, from.month, from.day + 1);
      final until = next.isBefore(end) ? next : end;
      final seconds = until.difference(from).inSeconds;
      history = history._updateDay(from, (d) => d.addProtected(seconds));
      from = until;
    }
    return history;
  }

  InsightsHistory addAttempt(
    DateTime at, {
    required bool connected,
    required String method,
    Duration took = Duration.zero,
  }) => _updateDay(
    at,
    (d) => d.addAttempt(
      connected: connected,
      method: method,
      seconds: took.inSeconds,
    ),
  );

  InsightsHistory addSpeed(SpeedRecord record) {
    final all = [...speeds, record];
    return InsightsHistory(
      days: days,
      speeds: all.length > keepSpeeds
          ? all.sublist(all.length - keepSpeeds)
          : all,
    );
  }

  /// Only what falls in the last [keepDays] days before [now].
  InsightsHistory pruned(DateTime now) {
    final oldest = DayUsage.keyOf(
      DateTime(now.year, now.month, now.day - (keepDays - 1)),
    );
    bool recent(String day) => day.compareTo(oldest) >= 0;
    return InsightsHistory(
      days: days.where((d) => recent(d.day)).toList(),
      speeds: speeds.where((s) => recent(s.day)).toList(),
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
    return InsightsHistory(days: updated, speeds: speeds);
  }

  Map<String, Object> toJson() => {
    'v': 1,
    'days': [for (final d in days) d.toJson()],
    'speeds': [for (final s in speeds) s.toJson()],
  };

  static InsightsHistory fromJson(Object? json) {
    if (json is! Map) return const InsightsHistory();
    List<T> list<T>(String key, T? Function(Object?) parse) {
      final raw = json[key];
      return raw is List ? raw.map(parse).whereType<T>().toList() : <T>[];
    }

    return InsightsHistory(
      days: list('days', DayUsage.fromJson),
      speeds: list('speeds', SpeedRecord.fromJson),
    );
  }
}
