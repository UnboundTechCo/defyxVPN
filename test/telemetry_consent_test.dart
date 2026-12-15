import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The Firebase path, on every host: the Linux runner would go desktop.
  setUpAll(() => TelemetryConsent.isDesktopOverride = false);
  tearDownAll(() => TelemetryConsent.isDesktopOverride = null);

  group('TelemetryConsent.load', () {
    test('is on when the user never turned it off', () async {
      SharedPreferences.setMockInitialValues({});
      await TelemetryConsent.load(await SharedPreferences.getInstance());
      expect(TelemetryConsent.isGranted, isTrue);
    });

    test('stays off once the user turned it off', () async {
      SharedPreferences.setMockInitialValues({'telemetry_consent': false});
      await TelemetryConsent.load(await SharedPreferences.getInstance());
      expect(TelemetryConsent.isGranted, isFalse);
    });

    test('is on without preferences', () async {
      await TelemetryConsent.load(null);
      expect(TelemetryConsent.isGranted, isTrue);
    });

    group('where consent comes first', () {
      setUp(() => ConsentRegion.requiresOptIn = true);
      tearDown(() => ConsentRegion.requiresOptIn = false);

      test('is off until the user agrees', () async {
        SharedPreferences.setMockInitialValues({});
        await TelemetryConsent.load(await SharedPreferences.getInstance());
        expect(TelemetryConsent.isGranted, isFalse);
        expect(TelemetryConsent.asksConsent, isTrue);
      });

      test('is on once the user agreed', () async {
        SharedPreferences.setMockInitialValues({'telemetry_consent': true});
        await TelemetryConsent.load(await SharedPreferences.getInstance());
        expect(TelemetryConsent.isGranted, isTrue);
      });
    });
  });

  group('TelemetryConsent.discardOnLoad', () {
    test('deletes stored reports while the user has declined', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: true, granted: false),
        isTrue,
      );
    });

    test('keeps them after an agreement', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: true, granted: true),
        isFalse,
      );
    });

    test('keeps them while it is on by default', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: false, granted: true),
        isFalse,
      );
    });

    test('keeps them until a user who is asked answers', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: false, granted: false),
        isFalse,
      );
    });
  });
}
