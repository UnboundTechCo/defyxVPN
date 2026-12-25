// Into, inside and out of Premium: nothing slides, and Back returns to where
// the marketplace was opened from.

import 'dart:async';

import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/router/page_transitions.dart';
import 'package:defyx_vpn/app/router/premium_route.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_wallet_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_premium_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/fake_flowline_service.dart';
import 'helpers/premium_landing_harness.dart';

/// Preferences with its Premium card, the marketplace and the Premium page,
/// with the app's pages for them.
GoRouter _preferencesRouter() => GoRouter(
  initialLocation: DefyxVPNRoutes.settings.route,
  routes: [
    ShellRoute(
      pageBuilder: (_, state, child) =>
          NoTransitionPage<void>(key: state.pageKey, child: child),
      routes: [
        GoRoute(
          path: DefyxVPNRoutes.settings.route,
          pageBuilder: (_, state) => createPageAnimation(
            Scaffold(
              body: Consumer(
                builder: (_, ref, _) => SettingsPremiumWidget(ref: ref),
              ),
            ),
            state.pageKey,
            SlideDirection.rightToLeft,
          ),
        ),
        GoRoute(
          path: DefyxVPNRoutes.premiumMarketplace.route,
          pageBuilder: (_, state) =>
              createInstantPage(const PremiumScreen(), state.pageKey),
        ),
      ],
    ),
    premiumRoute(),
  ],
);

final _back = find.byWidgetPredicate(
  (w) =>
      w is SvgPicture &&
      w.bytesLoader is SvgAssetLoader &&
      (w.bytesLoader as SvgAssetLoader).assetName == AppIconPaths.arrowLeftPath,
);

Future<void> _pump(
  WidgetTester tester,
  GoRouter Function(ProviderContainer container) routerOf,
) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      authProvider.overrideWith(() => FakeAuth(true)),
      premiumStatusProvider.overrideWithValue(null),
      flowlineServiceProvider.overrideWithValue(FakeFlowlineService()),
      balanceProvider.overrideWith((ref) => Completer<double>().future),
      plansProvider.overrideWith((ref) async => []),
      currentRouteOverride,
    ],
  );
  addTearDown(container.dispose);
  final router = routerOf(container);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// The next frames show [page] in place, and alone.
Future<void> _expectAtOnce(WidgetTester tester, Type page, Type left) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
  expect(tester.getTopLeft(find.byType(page)), Offset.zero);
  expect(find.byType(left), findsNothing);
}

void main() {
  testWidgets('the app\'s router: from the Premium page to the marketplace '
      'and back, at once', (tester) async {
    await _pump(
      tester,
      (container) =>
          container.read(routerProvider)..go(DefyxVPNRoutes.premium.route),
    );
    await tester.tap(find.text("LET'S EXPLORE"));
    await _expectAtOnce(tester, PremiumScreen, PremiumLandingScreen);

    await tester.tap(_back);
    await _expectAtOnce(tester, PremiumLandingScreen, PremiumScreen);
  });

  for (final (name, goBack) in <(String, Future<void> Function(WidgetTester))>[
    ('the back button', (tester) => tester.tap(_back)),
    ('the system Back', (tester) => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('opened from Preferences, $name returns there at once', (
      tester,
    ) async {
      await _pump(tester, (_) {
        final router = _preferencesRouter();
        addTearDown(router.dispose);
        return router;
      });
      await tester.tap(find.byType(SettingsPremiumWidget));
      await _expectAtOnce(tester, PremiumScreen, PremiumLandingScreen);

      await goBack(tester);
      await _expectAtOnce(tester, SettingsPremiumWidget, PremiumScreen);
      expect(find.byType(PremiumLandingScreen), findsNothing);
    });
  }
}
