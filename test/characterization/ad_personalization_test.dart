// Characterization: AdPersonalizationNotifier on platforms without ATT (every
// test host), including the SharedPreferences keys it writes. Pins it before
// ad_personalization_provider.dart is split into state, notifier and store.
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/application/ad_personalization_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> start(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(adPersonalizationProvider);
    await pumpEventQueue();
    return container;
  }

  test('starts not determined, before anything is loaded', () {
    final initial = AdPersonalizationState.initial();
    expect(initial.attStatus, TrackingStatus.notDetermined);
    expect(initial.canUsePersonalizedAds, isFalse);
    expect(initial.lastChecked, isNull);
    expect(initial.consentFlowComplete, isFalse);
    expect(initial.vpnProfileSetup, isFalse);
    expect(initial.adMobInitializationStarted, isFalse);
  });

  test(
    'without ATT: authorized, personalized, and saved under fixed keys',
    () async {
      final container = await start({});
      final state = container.read(adPersonalizationProvider);
      expect(state.attStatus, TrackingStatus.authorized);
      expect(state.canUsePersonalizedAds, isTrue);
      expect(state.lastChecked, isNotNull);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt('ad_personalization_state_att_status'),
        TrackingStatus.authorized.index,
      );
      expect(prefs.getBool('ad_personalization_state_can_personalize'), isTrue);
      expect(
        prefs.getBool('ad_personalization_state_vpn_profile_setup'),
        isFalse,
      );
    },
  );

  test('a saved VPN profile flag is kept; marking it saves it', () async {
    var container = await start({
      'ad_personalization_state_vpn_profile_setup': true,
    });
    expect(container.read(adPersonalizationProvider).vpnProfileSetup, isTrue);

    container = await start({});
    container.read(adPersonalizationProvider.notifier).markVpnProfileSetup();
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('ad_personalization_state_vpn_profile_setup'), isTrue);
  });

  test('flags, ATT calls, UMP and request extras', () async {
    final container = await start({});
    final notifier = container.read(adPersonalizationProvider.notifier);
    notifier
      ..markConsentFlowComplete()
      ..markAdMobInitializationStarted();
    final state = container.read(adPersonalizationProvider);
    expect(state.consentFlowComplete, isTrue);
    expect(state.adMobInitializationStarted, isTrue);

    expect(await notifier.requestATT(), TrackingStatus.authorized);
    await notifier.checkTrackingStatus();
    expect(
      container.read(adPersonalizationProvider).attStatus,
      TrackingStatus.authorized,
    );
    expect(notifier.shouldRequestUMP, isTrue);
    expect(notifier.getAdRequestExtras(), {
      'npa': '0',
      'att_status': 'authorized',
    });
  });

  test('copyWith changes only what it is given', () {
    final changed = AdPersonalizationState.initial().copyWith(
      canUsePersonalizedAds: true,
    );
    expect(changed.canUsePersonalizedAds, isTrue);
    expect(changed.attStatus, TrackingStatus.notDetermined);
    expect(changed.vpnProfileSetup, isFalse);
  });
}
