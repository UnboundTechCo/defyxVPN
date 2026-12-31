import 'package:defyx_vpn/app/desktop/column_barriers.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/splash/presentation/splash_screen.dart';
import 'package:defyx_vpn/features/settings/presentation/screens/settings_screen.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/split_tunnel_screen.dart';
import 'package:defyx_vpn/features/speed_test/presentation/screens/speed_test_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:defyx_vpn/app/router/app_shell.dart';
import 'package:defyx_vpn/app/router/page_transitions.dart';
import 'package:defyx_vpn/app/router/premium_route.dart';
import 'package:defyx_vpn/app/router/safe_back_button_dispatcher.dart';
import 'package:defyx_vpn/app/router/top_page.dart';

/// [routerProvider]'s router for MaterialApp.router, behind a
/// [SafeBackButtonDispatcher].
final routerConfigProvider = Provider((ref) {
  final router = ref.watch(routerProvider);
  return RouterConfig(
    routeInformationProvider: router.routeInformationProvider,
    routeInformationParser: router.routeInformationParser,
    routerDelegate: router.routerDelegate,
    backButtonDispatcher: SafeBackButtonDispatcher(),
  );
});

final routerProvider = Provider<GoRouter>((ref) {
  final barriers = ref.watch(columnBarriersProvider);
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    observers: [barriers.observer()],
    initialLocation: DefyxVPNRoutes.splash.route,
    routes: [
      GoRoute(
        path: DefyxVPNRoutes.splash.route,
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        observers: [barriers.observer()],
        // Without a transition of its own: coming back to it from the Premium
        // page, which covers it, must not slide.
        pageBuilder: (context, state, child) => NoTransitionPage<void>(
          key: state.pageKey,
          child: AppShell(location: state.uri.path, child: child),
        ),
        routes: [
          GoRoute(
            path: DefyxVPNRoutes.main.route,
            pageBuilder: (context, state) => createPageAnimation(
              const MainScreen(),
              state.pageKey,
              SlideDirection.leftToRight,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.settings.route,
            pageBuilder: (context, state) => createPageAnimation(
              const SettingsScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.splitTunnel.route,
            pageBuilder: (context, state) => createPageAnimation(
              const SplitTunnelScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.speedTest.route,
            pageBuilder: (context, state) => createPageAnimation(
              const SpeedTestScreen(),
              state.pageKey,
              SlideDirection.leftToRight,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.insights.route,
            pageBuilder: (context, state) => createPageAnimation(
              const InsightsScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.premiumMarketplace.route,
            // Into and out of the Premium page without sliding.
            pageBuilder: (context, state) =>
                createInstantPage(const PremiumScreen(), state.pageKey),
          ),
        ],
      ),
      // Full screen over the shell, nav bar included.
      premiumRoute(),
    ],
  );
});

/// The page on top of [routerProvider]'s router, after go, push and pop.
final topPageProvider = ChangeNotifierProvider<TopPage>(
  (ref) => TopPage(ref.watch(routerProvider)),
);

/// What [currentRouteProvider] is in the app: the page on top.
final currentRouteOverride = currentRouteProvider.overrideWith(
  (ref) => ref.watch(topPageProvider).location,
);
