import 'package:defyx_vpn/features/vpn/domain/copy_warning_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 12, 26, 20);
  DateTime day(int n) => start.add(Duration(days: n));

  test('is due on the third day with a connection, not before', () {
    var schedule = const CopyWarningSchedule();
    for (final (n, due) in [(0, false), (4, false), (9, true)]) {
      schedule = schedule.connected(day(n));
      expect(schedule.isDue(day(n)), due, reason: 'day $n');
    }
  });

  test('a day counts once, however often it connects', () {
    var schedule = const CopyWarningSchedule();
    for (var i = 0; i < 5; i++) {
      schedule = schedule.connected(start.add(Duration(minutes: i)));
    }
    expect(schedule.days, 1);
    expect(schedule.isDue(start), isFalse);
  });

  test('comes back every three days', () {
    final warned = const CopyWarningSchedule(days: 3).warned(start);
    expect(warned.isDue(start), isFalse);
    expect(warned.isDue(day(2)), isFalse);
    expect(warned.isDue(day(3)), isTrue);
    expect(warned.connected(day(3)).warned(day(3)).isDue(day(5)), isFalse);
  });

  test('a clock that was a year ahead does not silence it', () {
    final warned = const CopyWarningSchedule(days: 3).warned(day(365));
    expect(warned.isDue(start), isTrue);
  });
}
