import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Shared by the ad connect-flow tests.

final adRefProvider = Provider<Ref>((ref) => ref);

ProviderContainer adTestContainer() {
  final container = ProviderContainer(
    // No real ad requests in tests: loads stop at the premium check.
    overrides: [adsAllowedProvider.overrideWithValue(false)],
  );
  addTearDown(container.dispose);
  return container;
}

NativeAd testNativeAd() => NativeAd(
  adUnitId: 'test',
  factoryId: 'test',
  listener: NativeAdListener(),
  request: const AdRequest(),
);
