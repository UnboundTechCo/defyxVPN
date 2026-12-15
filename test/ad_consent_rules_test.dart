import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/data/ad_readiness_store.dart';
import 'package:defyx_vpn/features/ads/domain/ad_consent_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('UMP runs on Android always, on iOS unless tracking was declined', () {
    for (final att in TrackingStatus.values) {
      expect(shouldRequestUmp(att, isIOS: false), isTrue);
    }
    expect(shouldRequestUmp(TrackingStatus.notDetermined, isIOS: true), isTrue);
    expect(shouldRequestUmp(TrackingStatus.authorized, isIOS: true), isTrue);
    expect(shouldRequestUmp(TrackingStatus.denied, isIOS: true), isFalse);
    expect(shouldRequestUmp(TrackingStatus.restricted, isIOS: true), isFalse);
  });

  test('tracking status sets personalization', () {
    const start = AdReadinessState(lastError: 'x');
    final allowed = withTrackingAllowed(start);
    expect(allowed.attStatus, TrackingStatus.authorized);
    expect(allowed.canUsePersonalizedAds, isTrue);
    expect(allowed.lastError, isNull);

    final denied = withTrackingStatus(allowed, TrackingStatus.denied);
    expect(denied.canUsePersonalizedAds, isFalse);
  });

  group('legacy migration', () {
    test('needs at least one old value', () {
      const none = LegacyAdReadiness(
        privacyShown: false,
        vpnSetup: false,
        attStatus: null,
      );
      expect(none.hasAny, isFalse);
    });

    test('maps the old keys onto the new state', () {
      final migrated = LegacyAdReadiness(
        privacyShown: false,
        vpnSetup: true,
        attStatus: TrackingStatus.authorized.index,
      ).migrate(isIOS: true);
      expect(migrated.privacyAccepted, isTrue);
      expect(migrated.attStatus, TrackingStatus.authorized);
      expect(migrated.canUsePersonalizedAds, isTrue);
      expect(migrated.consentComplete, isFalse);
    });

    test('a missing or bad ATT index falls back by platform', () {
      const bad = LegacyAdReadiness(
        privacyShown: true,
        vpnSetup: false,
        attStatus: 99,
      );
      expect(bad.migrate(isIOS: true).attStatus, TrackingStatus.notDetermined);
      expect(bad.migrate(isIOS: false).attStatus, TrackingStatus.authorized);
      expect(bad.migrate(isIOS: false).canUsePersonalizedAds, isFalse);
    });
  });

  group('AdReadinessStore', () {
    const store = AdReadinessStore();

    test('keys stay the same', () {
      expect(AdReadinessStore.storageKey, 'ad_readiness_state_v1');
      expect(AdReadinessStore.legacyPrivacyShownKey, 'privacy_notice_shown');
      expect(
        AdReadinessStore.legacyVpnSetupKey,
        'ad_personalization_state_vpn_profile_setup',
      );
      expect(
        AdReadinessStore.legacyAttStatusKey,
        'ad_personalization_state_att_status',
      );
      expect(
        AdReadinessStore.legacyCanPersonalizeKey,
        'ad_personalization_state_can_personalize',
      );
    });

    test('state round-trips; nothing saved loads as null', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await store.load(), isNull);
      await store.save(const AdReadinessState(privacyAccepted: true));
      expect((await store.load())!.privacyAccepted, isTrue);
    });

    test('legacy keys are read, then removed', () async {
      SharedPreferences.setMockInitialValues({
        'privacy_notice_shown': true,
        'ad_personalization_state_att_status': 3,
        'ad_personalization_state_can_personalize': true,
        'other': 1,
      });
      final legacy = (await store.readLegacy())!;
      expect(legacy.privacyShown, isTrue);
      expect(legacy.vpnSetup, isFalse);
      expect(legacy.attStatus, 3);

      await store.removeLegacy();
      expect(await store.readLegacy(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'other'});
    });
  });
}
