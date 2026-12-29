// UsageCount.countToday: when the daily count goes out (split from
// usage_count_test.dart).
import 'dart:io';

import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

    test('says who signed the build, also in a copy', () async {
      addTearDown(AppIntegrity.reset);
      await AppIntegrity.check(
        signers: () async => [List.filled(32, 'AB').join(':')],
      );
      expect(AppIntegrity.isOfficial, isFalse);
      await UsageCount.countToday(now: now);
      expect(sent.single, containsPair('signer', 'AB' * 32));
      expect(sent.single, containsPair('app_name', 'Defyx'));
      expect(
        sent.single,
        containsPair('package_name', 'de.unboundtech.defyxvpn'),
      );
    });

    test('says which store an Android install came from', () async {
      final platform = UsageCount.platform;
      addTearDown(() => UsageCount.platform = platform);
      UsageCount.platform = () => 'android';
      PackageInfo.setMockInitialValues(
        appName: 'Defyx',
        packageName: 'de.unboundtech.defyxvpn',
        version: '6.9.3',
        buildNumber: '386',
        buildSignature: '',
        installerStore: 'com.android.vending',
      );
      await UsageCount.countToday(now: now);
      expect(sent.single, containsPair('installer', 'googlePlay'));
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
      UsageCount.isEnabled = () => false; // debug or no API URL
      await UsageCount.countToday(now: now);
      expect(sent, isEmpty);
    });
  });
}
