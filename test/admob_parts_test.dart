import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/google/ad_retry_policy.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_preflight.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_request.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

NativeAd _ad() => NativeAd(
  adUnitId: 'test',
  factoryId: 'test',
  listener: NativeAdListener(),
  request: const AdRequest(),
);

AdLoadResult _failure(String code, [String message = '']) =>
    AdLoadResult.failure(errorCode: code, errorMessage: message);

void main() {
  test('requests go out only while the tunnel is down', () {
    for (final status in ConnectionStatus.values) {
      expect(
        adMobTunnelDown(status),
        status == ConnectionStatus.disconnected ||
            status == ConnectionStatus.error,
      );
    }
  });

  test('the request keeps its keywords, page and extras', () {
    final request = adMobRequest({'att_status': 'authorized'});
    expect(request.keywords, contains('vpn'));
    expect(request.keywords, hasLength(20));
    expect(request.contentUrl, 'https://defyxvpn.com');
    expect(request.extras, {
      'app_category': 'utilities',
      'app_subcategory': 'vpn',
      'placement': 'main_screen_disconnected',
      'att_status': 'authorized',
    });
  });

  testWidgets('retries after 20s, then 60s, then stop', (tester) async {
    final retry = AdMobRetry();
    addTearDown(retry.cancel);
    var runs = 0;
    void fail() => retry.schedule(_failure('3', 'No fill.'), () => runs++);

    fail();
    await tester.pump(const Duration(seconds: 19));
    expect(runs, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(runs, 1);

    fail();
    await tester.pump(const Duration(seconds: 60));
    expect(runs, 2);

    fail(); // No retries left.
    await tester.pump(const Duration(seconds: 120));
    expect(runs, 2);

    retry.succeeded();
    fail();
    await tester.pump(const Duration(seconds: 20));
    expect(runs, 3);

    retry.reset();
    retry.schedule(_failure('1', 'Invalid request'), () => runs++);
    await tester.pump(const Duration(seconds: 120));
    expect(runs, 3);
  });

  test('the retryable errors', () {
    expect(isRetryableAdLoad(_failure('9')), isTrue);
    expect(
      isRetryableAdLoad(_failure('0', 'Retrieve required value failed')),
      isFalse,
    );
    expect(adMobRetryDelays, const [
      Duration(seconds: 20),
      Duration(seconds: 60),
    ]);
  });

  group('AdMobSlots', () {
    test('a held ad is fresh until seen', () {
      final slots = AdMobSlots();
      expect(slots.hasFreshUnseenAd, isFalse);
      slots.hold(_ad(), DateTime.now());
      expect(slots.hasFreshUnseenAd, isTrue);
      slots.adSeen = true;
      expect(slots.hasFreshUnseenAd, isFalse);
    });

    test('an ad held 50 minutes is too old to show', () {
      final slots = AdMobSlots()
        ..hold(_ad(), DateTime.now().subtract(AdMobSlots.maxHeldAge));
      expect(slots.hasFreshUnseenAd, isFalse);
    });

    test('release and next', () {
      final slots = AdMobSlots()..hold(_ad(), DateTime.now());
      slots.release();
      expect(slots.ad, isNull);
      expect(slots.adLoadedAt, isNull);

      final next = _ad();
      slots.holdNext(next);
      expect(slots.nextAd, same(next));
      expect(slots.nextAdLoadedAt, isNotNull);
      slots.disposeNext();
      expect(slots.nextAd, isNull);
    });
  });
}
