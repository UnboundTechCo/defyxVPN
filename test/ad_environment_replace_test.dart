// The ad strategy manager is rebuilt when the ad environment changes; a
// load still on its way must then stop instead of reading the old Ref.

import 'dart:async';

import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Crashlytics, 5.16.5 and 5.16.10: the ad environment changed while a
  // load waited on AdMob, and the load then read through the manager's Ref
  // before the provider built the next manager. Riverpod refuses that
  // ("Cannot use ref functions after the dependency of a provider changed").
  test('a load on its way stops when the ad environment changes', () async {
    final version = Completer<String>();
    const adMob = MethodChannel('plugins.flutter.io/google_mobile_ads');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(adMob, (call) async {
      if (call.method == 'MobileAds#getVersionString') return version.future;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(adMob, null));

    var adMobDisabled = false;
    final container = ProviderContainer(
      overrides: [
        adsAllowedProvider.overrideWithValue(true),
        adEnvironmentProvider.overrideWith(
          () => AdEnvironmentNotifier(
            isAdMobDisabled: () async => adMobDisabled,
            isMobile: true,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(adStrategyManagerProvider, (_, _) {});
    await pumpEventQueue();
    // Built, and its start-up preload is waiting on AdMob.
    expect(container.read(adStrategyManagerProvider)?.hasGoogleStrategy, true);

    adMobDisabled = true;
    await container.read(adEnvironmentProvider.notifier).refresh();
    version.complete('24.0.0'); // Before the next manager is built.
    await pumpEventQueue();

    expect(container.read(adStrategyManagerProvider)?.hasGoogleStrategy, false);
  });
}
