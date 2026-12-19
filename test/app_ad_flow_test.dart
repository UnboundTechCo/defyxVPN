// The app-wide ad listeners (AppAdFlow).

import 'package:defyx_vpn/app/bootstrap/app_ad_flow.dart';
import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _premium = StateProvider<bool?>((ref) => null);

void main() {
  // Debug builds, at launch: the server settings said "not premium" in the
  // frame that built the ad manager. The manager's start-up load read that
  // first, so the listener heard of it while the manager was still being
  // built, and read the manager ("Tried to read the state of an
  // uninitialized provider").
  testWidgets('ads allowed while the ad manager is being built', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const adMob = MethodChannel('plugins.flutter.io/google_mobile_ads');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(adMob, (call) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(adMob, null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          premiumStatusProvider.overrideWith((ref) => ref.watch(_premium)),
          adEnvironmentProvider.overrideWith(
            () => AdEnvironmentNotifier(
              isAdMobDisabled: () async => false,
              isMobile: true,
            ),
          ),
        ],
        child: Consumer(
          builder: (_, ref, _) {
            AppAdFlow(ref).listen();
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SizedBox)),
    );
    expect(
      container.read(adEnvironmentProvider).valueOrNull?.shouldInitializeAdMob,
      isTrue,
    );

    // The settings arrive, and in the same frame the ad box asks for the
    // manager.
    container.read(_premium.notifier).state = false;
    expect(container.read(adStrategyManagerProvider)?.hasGoogleStrategy, true);
    await tester.pump();
    await tester.pump();

    expect(container.read(adsAllowedProvider), isTrue);
  });
}
