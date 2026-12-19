import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/application/ad_consent_flow.dart';
import 'package:defyx_vpn/features/ads/application/ad_tracking_prompt.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Platform implements AdConsentPlatform {
  _Platform({this.isIOS = false});

  @override
  final bool isIOS;
  bool allowAds = true;
  TrackingStatus status = TrackingStatus.authorized;
  int prompts = 0;

  @override
  Future<bool> canRequestAds() async => allowAds;

  @override
  Future<TrackingStatus> trackingStatus() async => status;

  @override
  Future<TrackingStatus> requestTracking() async {
    prompts++;
    return status;
  }
}

class _Steps implements AdFlowSteps {
  _Steps(this.current);

  @override
  AdReadinessState current;
  final log = <String>[];

  @override
  Future<void> recordAttempt() async => log.add('attempt');

  @override
  Future<void> recordError(String error) async => log.add('error $error');

  @override
  Future<void> markConsentComplete() async => log.add('complete');

  @override
  void revokeConsent() => log.add('revoke');

  @override
  Future<void> checkATTStatus() async => log.add('check');

  @override
  Future<void> requestATTAuthorization() async => log.add('request');
}

const _ready = AdReadinessState(
  privacyAccepted: true,
  attStatus: TrackingStatus.authorized,
);

void main() {
  test('does nothing before the privacy notice was accepted', () async {
    final steps = _Steps(const AdReadinessState());
    await AdConsentFlow(steps, _Platform()).run((_) async => false);
    expect(steps.log, isEmpty);
  });

  test('earlier consent starts AdMob early, then completes', () async {
    final steps = _Steps(_ready);
    await AdConsentFlow(steps, _Platform()).run((_) async => false);
    expect(steps.log, ['attempt', 'complete', 'complete']);
  });

  test('a shown form drops what loaded on the earlier consent', () async {
    final steps = _Steps(_ready);
    await AdConsentFlow(steps, _Platform()).run((_) async => true);
    expect(steps.log, ['attempt', 'complete', 'revoke', 'complete']);
  });

  test('UMP refusing ads keeps AdMob off', () async {
    final steps = _Steps(_ready);
    final platform = _Platform()..allowAds = false;
    await AdConsentFlow(steps, platform).run((_) async => false);
    expect(steps.log, ['attempt', 'error UMP consent not obtained']);
  });

  test('on iOS the tracking prompt follows the consent check', () async {
    final steps = _Steps(
      _ready.copyWith(attStatus: TrackingStatus.notDetermined),
    );
    await AdConsentFlow(steps, _Platform(isIOS: true)).run((ump) async {
      steps.log.add('ump $ump');
      return false;
    });
    expect(steps.log, ['attempt', 'ump true', 'check', 'request', 'complete']);
  });

  test('a failing consent check is recorded, not thrown', () async {
    final steps = _Steps(_ready);
    await AdConsentFlow(
      steps,
      _Platform(),
    ).run((_) async => throw StateError('boom'));
    expect(steps.log.last, startsWith('error Bad state: boom'));
  });

  group('AdTrackingPrompt', () {
    test('Android has no prompt', () async {
      final prompt = AdTrackingPrompt(_Platform());
      expect(await prompt.check(() => _ready), isNull);
      expect(await prompt.request(() => _ready), isNull);
    });

    test('iOS asks only while unanswered', () async {
      final platform = _Platform(isIOS: true)..status = TrackingStatus.denied;
      final prompt = AdTrackingPrompt(platform);
      expect(await prompt.request(() => _ready), isNull);

      final asked = await prompt.request(
        () => _ready.copyWith(attStatus: TrackingStatus.notDetermined),
      );
      expect(platform.prompts, 1);
      expect(asked!.attStatus, TrackingStatus.denied);
      expect(asked.canUsePersonalizedAds, isFalse);

      final checked = await prompt.check(() => _ready);
      expect(checked!.attStatus, TrackingStatus.denied);
    });
  });
}
