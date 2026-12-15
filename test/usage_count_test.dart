import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('pending', () {
    final monday = DateTime.utc(2026, 11, 30, 8); // ISO week 49

    test('a first count ever flags its week, month and install', () {
      final due = UsageCount.pending(
        const UsageCountState(install: 'new'),
        monday,
      )!;
      expect(due.day, '2026-11-30');
      expect(due.week, '2026-W49');
      expect(due.month, '2026-11');
      expect(
        [due.firstWeek, due.firstMonth, due.newInstall],
        [true, true, true],
      );
    });

    test('an install updated to this version is never new', () {
      final due = UsageCount.pending(
        const UsageCountState(install: 'existing'),
        monday,
      )!;
      expect(due.newInstall, isFalse);
    });

    test('nothing more on a day already counted', () {
      expect(
        UsageCount.pending(const UsageCountState(day: '2026-11-30'), monday),
        isNull,
      );
    });

    test('a later day in the same week and month flags neither', () {
      final due = UsageCount.pending(
        const UsageCountState(
          day: '2026-11-30',
          week: '2026-W49',
          month: '2026-11',
          install: 'counted',
        ),
        DateTime.utc(2026, 12, 1), // Tuesday, Dec 1, 00:00 UTC
      )!;
      expect(due.day, '2026-12-01');
      expect(due.firstWeek, isFalse); // Dec 1 is in week 49 too
      expect(due.firstMonth, isTrue); // but a new month
      expect(due.newInstall, isFalse);
    });

    test('a new week is flagged', () {
      final due = UsageCount.pending(
        const UsageCountState(
          day: '2026-11-29',
          week: '2026-W48',
          month: '2026-11',
        ),
        monday,
      )!;
      expect(due.firstWeek, isTrue);
      expect(due.firstMonth, isFalse);
    });

    test('days are UTC days', () {
      // 23:30 UTC on Nov 29 is already Nov 30 in Tehran; the count's day is UTC.
      final due = UsageCount.pending(
        const UsageCountState(),
        DateTime.utc(2026, 11, 29, 23, 30),
      )!;
      expect(due.day, '2026-11-29');
    });
  });

  // The server groups by the same ISO weeks (app-usage.service.spec.ts).
  for (final (day, week) in [
    (DateTime.utc(2026, 11, 30), '2026-W49'),
    (DateTime.utc(2026, 11, 29), '2026-W48'),
    (DateTime.utc(2026, 1, 1), '2026-W01'),
    (DateTime.utc(2024, 12, 30), '2025-W01'),
    (DateTime.utc(2027, 1, 1), '2026-W53'),
  ]) {
    test('$day is in $week', () => expect(UsageCount.isoWeek(day), week));
  }

  group('channelFor', () {
    test('keeps a build type that fits the platform', () {
      expect(UsageCount.channelFor('googlePlay', 'android'), 'googlePlay');
      expect(UsageCount.channelFor('github', 'windows'), 'github');
      expect(UsageCount.channelFor('testFlight', 'macos'), 'testFlight');
    });

    test('reports other for one that can not be right', () {
      // Windows CI builds don't set the build type and keep appStore.
      expect(UsageCount.channelFor('appStore', 'windows'), 'other');
      expect(UsageCount.channelFor('googlePlay', 'ios'), 'other');
      expect(UsageCount.channelFor('unknown', 'android'), 'other');
    });
  });

  group('recordInstallState', () {
    test('a fresh install, with nothing stored yet, is new', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await UsageCount.recordInstallState(prefs);
      expect(prefs.getString(UsageCount.installKey), 'new');
    });

    test('an install with earlier preferences is an update', () async {
      SharedPreferences.setMockInitialValues({'telemetry_consent': false});
      final prefs = await SharedPreferences.getInstance();
      await UsageCount.recordInstallState(prefs);
      expect(prefs.getString(UsageCount.installKey), 'existing');
    });

    test('is decided once', () async {
      SharedPreferences.setMockInitialValues({
        UsageCount.installKey: 'counted',
      });
      final prefs = await SharedPreferences.getInstance();
      await UsageCount.recordInstallState(prefs);
      expect(prefs.getString(UsageCount.installKey), 'counted');
    });
  });
}
