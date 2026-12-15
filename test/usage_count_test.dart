import 'dart:io';

import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  group('countToday', () {
    final sent = <Map<String, Object>>[];
    var accept = true;
    final now = DateTime.utc(2026, 11, 30, 8);

    setUp(() async {
      sent.clear();
      accept = true;
      PackageInfo.setMockInitialValues(
        appName: 'Defyx',
        packageName: 'de.unboundtech.defyxvpn',
        version: '5.16.9',
        buildNumber: '340',
        buildSignature: '',
      );
      SharedPreferences.setMockInitialValues({UsageCount.installKey: 'new'});
      await TelemetryConsent.load(null); // on by default
      UsageCount.isEnabled = () => true;
      UsageCount.send = (body) async {
        sent.add(body);
        return accept;
      };
    });

    test(
      'sends one count a day, with nothing that identifies anyone',
      () async {
        await UsageCount.countToday(now: now);
        await UsageCount.countToday(now: now.add(const Duration(hours: 5)));

        expect(sent, hasLength(1));
        expect(
          sent.single.keys,
          unorderedEquals([
            'platform',
            'channel',
            'version',
            'tv',
            'consent',
            'first_week',
            'first_month',
            'new_install',
          ]),
        );
        expect(sent.single, containsPair('version', '5.16.9+340'));
        expect(sent.single, containsPair('new_install', true));
        expect(sent.single, containsPair('consent', 'yes'));

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(UsageCount.installKey), 'counted');
      },
    );

    // A timeout can hide that the server took it: never send a day twice.
    test('a count without an answer is not sent again that day', () async {
      accept = false;
      await UsageCount.countToday(now: now);
      accept = true;
      await UsageCount.countToday(now: now);

      expect(sent, hasLength(1));
      await UsageCount.countToday(now: now.add(const Duration(days: 1)));
      expect(sent, hasLength(2));
      expect(sent.last, containsPair('new_install', false));
    });

    test('a send that throws still marks the day', () async {
      UsageCount.send = (body) async {
        sent.add(body);
        throw const SocketException('timed out');
      };
      await UsageCount.countToday(now: now);
      await UsageCount.countToday(now: now);
      expect(sent, hasLength(1));
    });

    test('reports usage statistics turned off', () async {
      SharedPreferences.setMockInitialValues({
        UsageCount.installKey: 'new',
        'telemetry_consent': false,
      });
      await TelemetryConsent.load(await SharedPreferences.getInstance());
      await UsageCount.countToday(now: now);
      expect(sent.single, containsPair('consent', 'no'));
    });

    test('nothing goes out when counting is off', () async {
      UsageCount.isEnabled = () => false; // debug, repackaged or no API URL
      await UsageCount.countToday(now: now);
      expect(sent, isEmpty);
    });
  });
}
