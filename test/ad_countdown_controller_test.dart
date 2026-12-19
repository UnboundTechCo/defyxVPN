import 'package:defyx_vpn/features/ads/application/ad_countdown_controller.dart';
import 'package:defyx_vpn/features/ads/data/ad_countdown_store.dart';
import 'package:defyx_vpn/features/ads/domain/ad_countdown_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('rules', () {
    const admob = AdsState(nativeAdIsLoaded: true);

    test('the next AdMob ad is requested at the lead second only', () {
      expect(shouldPreloadNextAd(adMobPreloadLeadSeconds, admob), isTrue);
      expect(shouldPreloadNextAd(adMobPreloadLeadSeconds + 1, admob), isFalse);
      expect(
        shouldPreloadNextAd(adMobPreloadLeadSeconds, const AdsState()),
        isFalse,
      );
      expect(
        shouldPreloadNextAd(
          adMobPreloadLeadSeconds,
          admob.copyWith(nextAdReady: true),
        ),
        isFalse,
      );
      expect(
        shouldPreloadNextAd(
          adMobPreloadLeadSeconds,
          admob.copyWith(rotationCount: maxAdRotations),
        ),
        isFalse,
      );
    });

    test('rotation needs a ready ad and rotations left', () {
      expect(canRotateAd(const AdsState(nextAdReady: true)), isTrue);
      expect(canRotateAd(const AdsState()), isFalse);
      expect(
        canRotateAd(
          const AdsState(nextAdReady: true, rotationCount: maxAdRotations),
        ),
        isFalse,
      );
    });

    test('hiding clears every ad flag', () {
      final hidden = withAdsHidden(
        const AdsState(
          showCountdown: true,
          nativeAdIsLoaded: true,
          customImageUrl: 'a',
          customClickUrl: 'b',
          rotationCount: 2,
          nextAdReady: true,
        ),
      );
      expect(hidden.showCountdown, isFalse);
      expect(hidden.nativeAdIsLoaded, isFalse);
      expect(hidden.customImageUrl, '');
      expect(hidden.customClickUrl, '');
      expect(hidden.rotationCount, 0);
      expect(hidden.nextAdReady, isFalse);
    });
  });

  test('the store keeps the start under the same key', () async {
    const store = AdCountdownStore();
    expect(AdCountdownStore.startKey, 'ad_countdown_start_time');
    await store.saveStart(DateTime.fromMillisecondsSinceEpoch(42));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(AdCountdownStore.startKey), 42);
    await store.clearLeftover();
    expect(prefs.getInt(AdCountdownStore.startKey), isNull);
  });

  testWidgets('a finished countdown rotates, or hides the ad', (tester) async {
    var state = const AdsState(nativeAdIsLoaded: true, nextAdReady: true);
    final events = <String>[];
    final now = DateTime(2026, 1, 1);
    final controller =
        AdCountdownController(
            read: () => state,
            write: (next) => state = next,
            now: () => now,
          )
          ..onAdShouldRotate = (() => events.add('rotate'))
          ..onAdShouldDispose = (() => events.add('dispose'));
    addTearDown(controller.dispose);

    controller.start(2);
    expect(controller.lastAdShownAt, now);
    expect(state.showCountdown, isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(events, ['rotate']);

    state = state.copyWith(nextAdReady: false, countdown: 0);
    await tester.pump(const Duration(seconds: 1));
    expect(events, ['rotate', 'dispose']);
    expect(state.showCountdown, isFalse);
    expect(state.nativeAdIsLoaded, isFalse);

    await tester.pump(const Duration(seconds: 5));
    expect(events, ['rotate', 'dispose']); // The timer stopped.
  });

  testWidgets('stop hides the countdown and resets it', (tester) async {
    var state = const AdsState();
    final controller = AdCountdownController(
      read: () => state,
      write: (next) => state = next,
    );
    addTearDown(controller.dispose);

    controller.start(10);
    await tester.pump(const Duration(seconds: 2));
    expect(state.countdown, 8);
    controller.stop();
    expect(state.showCountdown, isFalse);
    expect(state.countdown, countdownDuration);
    await tester.pump(const Duration(seconds: 2));
    expect(state.countdown, countdownDuration);
  });
}
