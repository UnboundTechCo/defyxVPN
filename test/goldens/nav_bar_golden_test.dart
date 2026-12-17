// Golden: the nav bar as Figma "NavMenu v2" draws it — each tab selected,
// the quick menu open, and the story ring — in English and in Persian,
// where the bar keeps its left-to-right order.
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_fonts.dart';
import '../helpers/fake_secure_storage.dart';
import 'golden_harness.dart';

GoRouter _router(String location) => GoRouter(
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
        for (final route in [
          DefyxVPNRoutes.main,
          DefyxVPNRoutes.settings,
          DefyxVPNRoutes.speedTest,
          DefyxVPNRoutes.premium,
        ])
          GoRoute(path: route.route, builder: (_, _) => const SizedBox()),
      ],
    ),
  ],
);

void main() {
  for (final (name, route, language, overrides)
      in <(String, DefyxVPNRoutes, String, List<Override>)>[
        ('vpn', DefyxVPNRoutes.main, 'en', const []),
        ('preference', DefyxVPNRoutes.settings, 'en', const []),
        ('speed_test', DefyxVPNRoutes.speedTest, 'en', const []),
        ('premium', DefyxVPNRoutes.premium, 'en', const []),
        (
          'menu_open',
          DefyxVPNRoutes.main,
          'en',
          [currentScreenProvider.overrideWith((ref) => AppScreen.share)],
        ),
        (
          'story',
          DefyxVPNRoutes.main,
          'en',
          [hasUnseenStoryProvider.overrideWithValue(true)],
        ),
        ('vpn_fa', DefyxVPNRoutes.main, 'fa', const []),
      ]) {
    testWidgets('nav bar $name', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      tester.view.physicalSize = GoldenDevice.phone.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            secureStorageProvider.overrideWithValue(FakeSecureStorage()),
            ...overrides,
          ],
          child: ScreenUtilInit(
            designSize: GoldenDevice.phone.designSize,
            builder: (_, _) => MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router(route.route),
            ),
          ),
        ),
      );
      await loadAssets(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(DefyxNavBar),
        matchesGoldenFile(goldenFile('nav_bar_$name', GoldenDevice.phone)),
      );
    }, skip: goldenSkip != false);
  }
}
