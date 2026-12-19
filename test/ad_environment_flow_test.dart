// AdMob on/off decision and the per-launch consent flow.

import 'dart:async';

import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ad_environment.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A container whose ad environment asks [isAdMobDisabled]. The notifier
  /// is built, and its first refresh started, by the first read.
  ProviderContainer environment(
    Future<bool?> Function() isAdMobDisabled, {
    bool isMobile = true,
  }) {
    final container = ProviderContainer(
      overrides: [
        adEnvironmentProvider.overrideWith(
          () => AdEnvironmentNotifier(
            isAdMobDisabled: isAdMobDisabled,
            isMobile: isMobile,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AdEnvironmentNotifier', () {
    test('waits for the server settings, then decides', () async {
      bool? adMobDisabled; // Fresh install: nothing saved yet.
      final container = environment(() async => adMobDisabled);
      final notifier = container.read(adEnvironmentProvider.notifier);
      await pumpEventQueue();
      expect(container.read(adEnvironmentProvider).isLoading, isTrue);

      adMobDisabled = false; // The splash screen saved the settings.
      await notifier.refresh();
      expect(
        container.read(adEnvironmentProvider).value?.shouldInitializeAdMob,
        isTrue,
      );
    });

    test('notifies only when the decision changes', () async {
      var adMobDisabled = false;
      final container = environment(() async => adMobDisabled);
      final notifier = container.read(adEnvironmentProvider.notifier);
      await pumpEventQueue();

      final seen = <AsyncValue<AdEnvironment>>[];
      container.listen(adEnvironmentProvider, (_, next) => seen.add(next));

      await notifier.refresh(); // Same answer on every save...
      await notifier.refresh();
      expect(seen, isEmpty);

      adMobDisabled = true; // ...until the time zone gets listed.
      await notifier.refresh();
      expect(seen.single.value?.shouldInitializeAdMob, isFalse);
    });

    test('a save during a refresh is not lost', () async {
      final firstAnswerHeld = Completer<void>();
      final answers = [true, false];
      var calls = 0;
      final container = environment(() async {
        final answer = answers[calls++];
        if (calls == 1) await firstAnswerHeld.future;
        return answer;
      });
      final notifier = container.read(adEnvironmentProvider.notifier);

      unawaited(notifier.refresh()); // New settings while the first runs.
      firstAnswerHeld.complete();
      await pumpEventQueue();

      expect(calls, 2);
      expect(
        container.read(adEnvironmentProvider).value?.adMobIsDisabled,
        isFalse,
      );
    });

    test('desktop never initializes AdMob', () async {
      final container = environment(() async => true, isMobile: false);
      container.read(adEnvironmentProvider);
      await pumpEventQueue();
      expect(
        container.read(adEnvironmentProvider).value?.shouldInitializeAdMob,
        isFalse,
      );
    });

    test('a new flowline settings save asks again', () async {
      var adMobDisabled = false;
      final container = environment(() async => adMobDisabled);
      container.read(adEnvironmentProvider);
      await pumpEventQueue();

      adMobDisabled = true;
      container.read(flowlineSettingsRevisionProvider.notifier).state++;
      await pumpEventQueue();
      expect(
        container.read(adEnvironmentProvider).value?.adMobIsDisabled,
        isTrue,
      );
    });
  });

  test(
    'consent and AdMob setup are per launch; privacy acceptance is kept',
    () {
      // What older builds saved after the first successful run.
      const saved =
          '{"privacyAccepted":true,"attStatus":3,"consentComplete":true,'
          '"adMobInitialized":true,"canUsePersonalizedAds":true,'
          '"initAttempts":0,"version":1}';
      final restored = AdReadinessState.fromJsonString(saved);

      expect(restored.privacyAccepted, isTrue);
      expect(restored.consentComplete, isFalse);
      expect(restored.adMobInitialized, isFalse);
      expect(restored.canInitializeAdMob, isTrue);

      final resaved = AdReadinessState.fromJsonString(
        const AdReadinessState(
          privacyAccepted: true,
          consentComplete: true,
          adMobInitialized: true,
        ).toJsonString(),
      );
      expect(resaved.consentComplete, isFalse);
      expect(resaved.adMobInitialized, isFalse);
    },
  );

  test('flowline settings without fields read as empty lists', () {
    final empty = FlowlineSettings.fromJson({});
    expect(empty.disabledAdmob, isEmpty);
    expect(empty.baseUrls, isEmpty);

    final listed = FlowlineSettings.fromJson({
      'disabledAdmob': ['Asia/Tehran', 'general'],
      'backendUrls': ['https://example.com'],
    });
    expect(listed.disabledAdmob, ['asia/tehran', 'general']);
  });
}
