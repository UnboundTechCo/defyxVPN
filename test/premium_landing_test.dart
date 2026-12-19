import 'dart:convert';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/defyx_nav_item.dart';
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/router/premium_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this.loggedIn);

  final bool loggedIn;

  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: loggedIn);
}

class _LockImageBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      key == PremiumLandingScreen.lockImagePath
      ? ByteData.sublistView(_pixel)
      : rootBundle.load(key);
}

GoRouter _router(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    ShellRoute(
      builder: (context, state, child) => Scaffold(
        body: Stack(
          children: [
            child,
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: DefyxNavBar(),
            ),
          ],
        ),
      ),
      routes: [
        GoRoute(
          path: DefyxVPNRoutes.main.route,
          builder: (_, _) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: DefyxVPNRoutes.premiumMarketplace.route,
          builder: (_, _) => const Scaffold(body: Text('marketplace')),
        ),
      ],
    ),
    premiumRoute(),
  ],
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  GoRouter router, {
  required bool loggedIn,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [authProvider.overrideWith(() => _FakeAuth(loggedIn))],
  );
  addTearDown(container.dispose);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: DefaultAssetBundle(
        bundle: _LockImageBundle(),
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

final _close = find.byKey(const ValueKey('premium-close'));

Finder _navItem(AppScreen screen) => find.byWidgetPredicate(
  (widget) => widget is DefyxNavItem && widget.screen == screen,
);

void main() {
  testWidgets('the crown opens Premium over the screen and its nav bar; '
      'the × closes it back there', (tester) async {
    final router = _router(DefyxVPNRoutes.main.route);
    await _pump(tester, router, loggedIn: false);

    expect(find.byType(DefyxNavItem), findsNWidgets(5));

    await tester.tap(_navItem(AppScreen.premium));
    await tester.pumpAndSettle();

    expect(find.byType(PremiumLandingScreen), findsOneWidget);
    expect(find.byType(DefyxNavItem), findsNothing);
    expect(find.text('home'), findsNothing);

    await tester.tap(_close);
    await tester.pumpAndSettle();

    expect(find.byType(PremiumLandingScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(DefyxNavItem), findsNWidgets(5));
  });

  testWidgets('opened on its own, the × goes Home', (tester) async {
    final router = _router(DefyxVPNRoutes.premium.route);
    await _pump(tester, router, loggedIn: false);

    await tester.tap(_close);
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      DefyxVPNRoutes.main.route,
    );
    expect(find.text('home'), findsOneWidget);
  });

  for (final (loggedIn, label, tab) in [
    (false, 'UNLOCK ACCESS', PremiumTab.account),
    (true, "LET'S EXPLORE", PremiumTab.plans),
  ]) {
    testWidgets('signed ${loggedIn ? 'in' : 'out'}: $label opens the '
        '${tab.name} tab of the marketplace, without the nav bar', (
      tester,
    ) async {
      final router = _router(DefyxVPNRoutes.premium.route);
      final container = await _pump(tester, router, loggedIn: loggedIn);
      container.read(premiumTabProvider.notifier).state = PremiumTab.wallet;

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -1000),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        DefyxVPNRoutes.premiumMarketplace.route,
      );
      expect(container.read(premiumTabProvider), tab);
      expect(find.byType(DefyxNavItem), findsNothing);
    });
  }
}
