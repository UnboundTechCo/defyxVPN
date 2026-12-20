import 'dart:async';

import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/setup_wizard/setup_wizard_step.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/first_run_setup.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Logic implements MainScreenLogic {
  @override
  Future<void> triggerAutoConnectIfEnabled() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => TelemetryConsent.isDesktopOverride = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late WidgetRef ref;
  late AppLocalizations l10n;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    container = ProviderContainer(
      overrides: [
        adReadinessCoordinatorProvider.overrideWith(
          () => AdReadinessCoordinator(initializeSdk: () async {}),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              l10n = AppLocalizations.of(context);
              return const Scaffold();
            },
          ),
        ),
      ),
    );
  }

  bool privacyAccepted() =>
      container.read(adReadinessCoordinatorProvider).privacyAccepted;

  testWidgets('the wizard runs first, then the privacy notice is asked', (
    tester,
  ) async {
    await pumpApp(tester);
    final flowline = Completer<void>();
    var profiles = 0;
    unawaited(
      FirstRunSetup(
        ref,
        _Logic(),
        steps: [
          SetupWizardStep(
            title: (l) => l.setupWizardStepFlowline,
            run: () => flowline.future,
          ),
        ],
        prepareVpn: () async {
          profiles++;
          return true;
        },
      ).run(),
    );
    await tester.pump();

    expect(find.text(l10n.setupWizardTitle), findsOneWidget);
    expect(find.text(l10n.privacyNoticeTitle), findsNothing);

    flowline.complete();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text(l10n.setupWizardTitle), findsNothing);
    expect(find.text(l10n.privacyNoticeTitle), findsOneWidget);
    expect(profiles, 0);
    expect(privacyAccepted(), isFalse);

    await tester.tap(find.text(l10n.privacyNoticeGotIt));
    await tester.pumpAndSettle();
    expect(find.text(l10n.privacyNoticeTitle), findsNothing);
    expect(profiles, 1);
    expect(privacyAccepted(), isTrue);
  });

  testWidgets('no VPN profile: ads stay locked until the next start', (
    tester,
  ) async {
    await pumpApp(tester);
    unawaited(
      FirstRunSetup(
        ref,
        _Logic(),
        steps: const [],
        prepareVpn: () async => false,
      ).run(),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text(l10n.privacyNoticeGotIt));
    await tester.pumpAndSettle();
    expect(privacyAccepted(), isFalse);
  });
}
