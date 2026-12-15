// AdMob ads show from the connect tap: held while disconnected, shown at the
// tap, kept through connecting and connected, removed on disconnect.

import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/ad_flow_fixtures.dart';

final _refProvider = adRefProvider;
const _container = adTestContainer;
const _ad = testNativeAd;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // The connection notifier listens to the native VPN events.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          const EventChannel('com.defyx.vpn_events'),
          MockStreamHandler.inline(onListen: (_, _) {}),
        );
  });
  tearDown(() => GoogleAdStrategy.debugHoldAd(null));

  group('the AdMob ad', () {
    late ProviderContainer container;
    late GoogleAdStrategy strategy;

    void change(ConnectionStatus from, ConnectionStatus to) =>
        strategy.onConnectionStateChanged(
          ref: container.read(_refProvider),
          previous: from,
          current: to,
          hasInitialized: true,
          onRefreshNeeded: () {},
        );

    AdsState ads() => container.read(adsProvider);

    setUp(() {
      container = _container();
      strategy = GoogleAdStrategy(
        backgroundColor: const Color(0xFF19312F),
        cornerRadius: 10,
      );
      addTearDown(strategy.dispose);
    });

    test('shows at the connect tap and stays until disconnect', () {
      GoogleAdStrategy.debugHoldAd(_ad()); // Loaded while disconnected.
      expect(ads().nativeAdIsLoaded, isFalse); // Held, not shown.

      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isTrue);
      expect(ads().showCountdown, isTrue);
      expect(ads().countdown, adMobDisplaySeconds);

      change(ConnectionStatus.loading, ConnectionStatus.analyzing);
      change(ConnectionStatus.analyzing, ConnectionStatus.connected);
      expect(ads().nativeAdIsLoaded, isTrue); // Kept after connecting.

      expect(strategy.shownThisConnection, isTrue); // No in-house ad.

      change(ConnectionStatus.connected, ConnectionStatus.disconnected);
      expect(ads().nativeAdIsLoaded, isFalse);
      expect(ads().showCountdown, isFalse);
      expect(strategy.shownThisConnection, isFalse);
    });

    test('after a disconnect another ad shows', () {
      // Connected with no ad at the tap; an ad loaded meanwhile is held.
      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      change(ConnectionStatus.loading, ConnectionStatus.connected);
      GoogleAdStrategy.debugHoldAd(_ad());

      change(ConnectionStatus.connected, ConnectionStatus.disconnecting);
      expect(ads().nativeAdIsLoaded, isFalse);
      change(ConnectionStatus.disconnecting, ConnectionStatus.disconnected);
      expect(ads().nativeAdIsLoaded, isTrue);
      expect(ads().showCountdown, isTrue);
      expect(strategy.shownThisConnection, isFalse); // Not a connection's ad.
    });

    test('a tap while the post-disconnect ad is up keeps it', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      change(ConnectionStatus.connected, ConnectionStatus.disconnected);
      expect(ads().nativeAdIsLoaded, isTrue);

      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isTrue);
      expect(strategy.shownThisConnection, isTrue); // No in-house fallback.
    });

    test('the app starting only holds the ad', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      change(ConnectionStatus.disconnected, ConnectionStatus.disconnected);
      expect(ads().nativeAdIsLoaded, isFalse);
    });

    test('a failed connection removes the tap ad and shows none', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isTrue);
      change(ConnectionStatus.loading, ConnectionStatus.error);
      expect(ads().nativeAdIsLoaded, isFalse);
    });

    test('the tap after a failed connection shows it too', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      change(ConnectionStatus.error, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isTrue);
    });

    test('nothing shows when no ad is ready at the tap', () {
      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isFalse);
      expect(ads().showCountdown, isFalse);
    });

    test('a consent change drops the held ad', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      strategy.dropAds(container.read(_refProvider));

      // Nothing left to show at the tap.
      change(ConnectionStatus.disconnected, ConnectionStatus.loading);
      expect(ads().nativeAdIsLoaded, isFalse);
    });

    test('a consent change removes the ad on screen', () {
      GoogleAdStrategy.debugHoldAd(_ad());
      change(ConnectionStatus.connected, ConnectionStatus.disconnected);
      GoogleAdStrategy.debugSetNextAd(_ad());
      expect(ads().nativeAdIsLoaded, isTrue);

      strategy.dropAds(container.read(_refProvider));
      expect(ads().nativeAdIsLoaded, isFalse);
      expect(ads().showCountdown, isFalse);
      expect(strategy.isShowingAd, isFalse);
    });
  });

  test('a failed load is retried only when another try can succeed', () {
    AdLoadResult failure(String code, String message) =>
        AdLoadResult.failure(errorCode: code, errorMessage: message);

    expect(GoogleAdStrategy.isRetryable(failure('3', 'No fill.')), isTrue);
    expect(GoogleAdStrategy.isRetryable(failure('2', 'Network error')), isTrue);
    expect(
      GoogleAdStrategy.isRetryable(failure('0', 'Internal error.')),
      isTrue,
    );
    // Google's own asset is missing for this device: fails every time.
    expect(
      GoogleAdStrategy.isRetryable(
        failure('0', 'Retrieve required value in native ad response failed.'),
      ),
      isFalse,
    );
    expect(
      GoogleAdStrategy.isRetryable(failure('1', 'Invalid request')),
      isFalse,
    );
    expect(
      GoogleAdStrategy.isRetryable(failure('PREMIUM', 'No ads for premium')),
      isFalse,
    );
  });
}
