import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/application/ad_personalization_provider.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/data/ad_personalization_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _IOS implements AdConsentPlatform {
  TrackingStatus answer = TrackingStatus.denied;

  @override
  bool get isIOS => true;

  @override
  Future<bool> canRequestAds() async => true;

  @override
  Future<TrackingStatus> trackingStatus() async => answer;

  @override
  Future<TrackingStatus> requestTracking() async => answer;
}

void main() {
  test('keys stay the same', () {
    expect(
      AdPersonalizationStore.attStatusKey,
      'ad_personalization_state_att_status',
    );
    expect(
      AdPersonalizationStore.canPersonalizeKey,
      'ad_personalization_state_can_personalize',
    );
    expect(
      AdPersonalizationStore.vpnProfileSetupKey,
      'ad_personalization_state_vpn_profile_setup',
    );
  });

  test('state round-trips through the three keys', () async {
    SharedPreferences.setMockInitialValues({});
    const store = AdPersonalizationStore();
    expect(await store.read(), (attStatus: null, vpnProfileSetup: null));

    await store.save(
      AdPersonalizationState.initial().copyWith(
        attStatus: TrackingStatus.denied,
        vpnProfileSetup: true,
      ),
    );
    expect(await store.read(), (
      attStatus: TrackingStatus.denied.index,
      vpnProfileSetup: true,
    ));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AdPersonalizationStore.canPersonalizeKey), isFalse);
  });

  test('on iOS the saved status loads and a request updates it', () async {
    SharedPreferences.setMockInitialValues({
      AdPersonalizationStore.attStatusKey: TrackingStatus.authorized.index,
    });
    final platform = _IOS();
    final notifier = AdPersonalizationNotifier(platform: platform);
    addTearDown(notifier.dispose);
    await pumpEventQueue();
    expect(notifier.state.attStatus, TrackingStatus.authorized);
    expect(notifier.shouldRequestUMP, isTrue);

    expect(await notifier.requestATT(), TrackingStatus.denied);
    expect(notifier.state.canUsePersonalizedAds, isFalse);
    expect(notifier.shouldRequestUMP, isFalse);
    expect(notifier.getAdRequestExtras(), {'npa': '1', 'att_status': 'denied'});
  });
}
