// AdMob ads show from the connect tap: held while disconnected, shown at the
// tap, kept through connecting and connected, removed on disconnect.

import 'package:defyx_vpn/features/ads/application/ad_strategy_manager.dart';
import 'package:defyx_vpn/features/ads/domain/ad_environment.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_strategy.dart';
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

  group('which strategy fills the box', () {
    late ProviderContainer container;

    AdStrategyManager manager({required bool adMob}) {
      container = _container();
      final provider = Provider(
        (ref) => AdStrategyManager.create(
          ref: ref,
          environment: AdEnvironment(
            adMobIsDisabled: !adMob,
            isMobilePlatform: true,
            shouldInitializeAdMob: adMob,
          ),
        ),
      );
      return container.read(provider);
    }

    test('AdMob: from the connect tap on, nothing while disconnected', () {
      final m = manager(adMob: true);
      expect(m.getActiveStrategy(ConnectionStatus.disconnected), isNull);
      expect(m.getActiveStrategy(ConnectionStatus.error), isNull);
      expect(
        m.getActiveStrategy(ConnectionStatus.loading),
        isA<GoogleAdStrategy>(),
      );
      expect(
        m.getActiveStrategy(ConnectionStatus.analyzing),
        isA<GoogleAdStrategy>(),
      );

      // Connected: the AdMob ad from the tap while it is on screen...
      GoogleAdStrategy.debugHoldAd(_ad());
      m.googleStrategy!.onConnectionStateChanged(
        ref: container.read(_refProvider),
        previous: ConnectionStatus.disconnected,
        current: ConnectionStatus.loading,
        hasInitialized: true,
        onRefreshNeeded: () {},
      );
      expect(
        m.getActiveStrategy(ConnectionStatus.connected),
        isA<GoogleAdStrategy>(),
      );
      // ...and while disconnected only when an AdMob ad is on screen.
      expect(
        m.getActiveStrategy(ConnectionStatus.disconnected),
        isA<GoogleAdStrategy>(),
      );
    });

    test(
      'AdMob: connected with no AdMob ad on screen gets the in-house ad',
      () {
        // E.g. the app reopened while connected: the tap's ad died with it.
        final m = manager(adMob: true);
        expect(m.googleStrategy!.shownThisConnection, isFalse);
        expect(
          m.getActiveStrategy(ConnectionStatus.connected),
          isA<InternalAdStrategy>(),
        );
      },
    );

    test('AdMob off: in-house ads while connected only', () {
      final m = manager(adMob: false);
      expect(
        m.getActiveStrategy(ConnectionStatus.connected),
        isA<InternalAdStrategy>(),
      );
      expect(m.getActiveStrategy(ConnectionStatus.loading), isNull);
      expect(m.getActiveStrategy(ConnectionStatus.disconnected), isNull);
    });
  });

  group('in-house ads and DXcore switches', () {
    late ProviderContainer container;
    late AdStrategyManager m;

    setUp(() {
      container = _container();
      // Let the notifier's async state saves finish before the container
      // goes (teardowns run last-added first).
      addTearDown(pumpEventQueue);
      m = container.read(
        Provider(
          (ref) => AdStrategyManager.create(
            ref: ref,
            environment: const AdEnvironment(
              adMobIsDisabled: true,
              isMobilePlatform: true,
              shouldInitializeAdMob: false,
            ),
          ),
        ),
      );
    });

    ConnectionStateNotifier conn() =>
        container.read(connectionStateProvider.notifier);
    String? inHouseAd() => container.read(adsProvider).customImageUrl;

    test('an in-house ad stays through a switch and is not replaced', () {
      container
          .read(adsProvider.notifier)
          .setCustomAdData('https://ads.example/a.png', '');
      conn().setConnected();
      expect(
        m.getActiveStrategy(ConnectionStatus.connected),
        isA<InternalAdStrategy>(),
      );

      conn().setAnalyzing(); // DXcore switches method, tunnel stays up.
      expect(
        m.getActiveStrategy(ConnectionStatus.analyzing),
        isA<InternalAdStrategy>(),
      );

      conn().setConnected();
      expect(inHouseAd(), 'https://ads.example/a.png');
    });

    test('a fresh connect shows no leftover in-house ad while analyzing', () {
      container
          .read(adsProvider.notifier)
          .setCustomAdData('https://ads.example/old.png', '');
      conn().setLoading();
      conn().setAnalyzing();
      expect(m.getActiveStrategy(ConnectionStatus.analyzing), isNull);
    });

    test('a disconnect through disconnecting clears the in-house ad', () {
      container
          .read(adsProvider.notifier)
          .setCustomAdData('https://ads.example/a.png', '');
      conn().setConnected();
      conn().setDisconnecting();
      conn().setDisconnected();
      expect(inHouseAd(), isEmpty);
    });
  });
}
