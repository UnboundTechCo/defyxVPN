import 'dart:convert';

import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/app/router/premium_route.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// Signed in or out, as [loggedIn] says.
class FakeAuth extends AuthNotifier {
  FakeAuth(this.loggedIn);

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

/// Home and the marketplace under the nav bar, and the Premium page over
/// them.
GoRouter premiumRouter(String initialLocation) => GoRouter(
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

/// Pumps [router] on a [size] screen, signed in or not, with or without
/// Premium as [premium] says (null: not known yet), and the lock picture as
/// a single pixel. [overrides] come on top.
Future<ProviderContainer> pumpPremium(
  WidgetTester tester,
  GoRouter router, {
  required bool loggedIn,
  bool? premium,
  Size size = const Size(393, 852),
  Locale? locale,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      authProvider.overrideWith(() => FakeAuth(loggedIn)),
      premiumStatusProvider.overrideWithValue(premium),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: DefaultAssetBundle(
        bundle: _LockImageBundle(),
        child: ScreenUtilInit(
          designSize: appDesignSize(size),
          builder: (_, _) => MaterialApp.router(
            locale: locale,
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
