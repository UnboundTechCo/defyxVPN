import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_secure_storage.dart';

/// The screens the nav bar's tabs open, as empty pages.
const navBarRoutes = [
  DefyxVPNRoutes.main,
  DefyxVPNRoutes.settings,
  DefyxVPNRoutes.insights,
  DefyxVPNRoutes.speedTest,
  DefyxVPNRoutes.premium,
];

/// The nav bar over the app's background, as the shell shows it.
GoRouter navBarRouter(String location) => GoRouter(
  initialLocation: location,
  routes: [
    ShellRoute(
      builder: (context, state, child) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1C1C1C), Color(0xFF585858)],
            ),
          ),
          child: Stack(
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
      ),
      routes: [
        for (final route in navBarRoutes)
          GoRoute(path: route.route, builder: (_, _) => const SizedBox()),
      ],
    ),
  ],
);

/// Pumps the nav bar at [at] on a [size] screen with the app's ScreenUtil
/// set-up for [designSize]. [insets] are the system's (a notch in
/// landscape).
Future<GoRouter> pumpNavBar(
  WidgetTester tester, {
  required Size size,
  required Size designSize,
  DefyxVPNRoutes at = DefyxVPNRoutes.main,
  String language = 'en',
  EdgeInsets insets = EdgeInsets.zero,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final padding = FakeViewPadding(
    left: insets.left,
    top: insets.top,
    right: insets.right,
    bottom: insets.bottom,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
  final router = navBarRouter(at.route);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(FakeSecureStorage()),
        ...overrides,
      ],
      child: ScreenUtilInit(
        designSize: designSize,
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    ),
  );
  return router;
}
