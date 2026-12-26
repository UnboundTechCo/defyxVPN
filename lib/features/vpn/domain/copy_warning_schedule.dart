import 'package:flutter/foundation.dart';

/// When a repackaged copy of the app warns its user: on the third day it
/// connects, then every three days.
@immutable
class CopyWarningSchedule {
  const CopyWarningSchedule({this.days = 0, this.lastDay, this.warnedAt});

  static const firstOnDay = 3;
  static const repeatAfter = Duration(days: 3);

  /// Days with a connection so far.
  final int days;

  /// The last of them, as YYYY-MM-DD.
  final String? lastDay;

  final DateTime? warnedAt;

  /// With a connection at [now].
  CopyWarningSchedule connected(DateTime now) {
    final day = now.toIso8601String().substring(0, 10);
    if (day == lastDay) return this;
    return CopyWarningSchedule(
      days: days + 1,
      lastDay: day,
      warnedAt: warnedAt,
    );
  }

  /// With the warning shown at [now].
  CopyWarningSchedule warned(DateTime now) =>
      CopyWarningSchedule(days: days, lastDay: lastDay, warnedAt: now);

  /// Counted in both directions: a clock that was far ahead when the last
  /// warning came must not silence the next ones.
  bool isDue(DateTime now) {
    final last = warnedAt;
    if (last == null) return days >= firstOnDay;
    return now.difference(last).abs() >= repeatAfter;
  }
}
