import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/splash/presentation/splash_screen.dart';
import 'package:defyx_vpn/features/settings/presentation/screens/settings_screen.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/split_tunnel_screen.dart';
import 'package:defyx_vpn/features/speed_test/presentation/screens/speed_test_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/app/shell/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/app/router/page_transitions.dart';
import 'package:defyx_vpn/app/router/premium_route.dart';
import 'package:defyx_vpn/app/router/shell_back_handler.dart';
import 'package:defyx_vpn/app/router/safe_back_button_dispatcher.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';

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
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: DefyxVPNRoutes.splash.route,
    routes: [
      GoRoute(
        path: DefyxVPNRoutes.splash.route,
        builder: (context, state) => const SplashScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
          return ShellBackHandler(
            child: Scaffold(
              extendBody: true,
              body: Stack(
                children: [
                  child,
                  // The Defyx Assistant's button and chat, on the home
                  // screen only.
                  Positioned.fill(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final visible =
                            NavBarMetrics.hasAssistantButton &&
                            state.uri.path == DefyxVPNRoutes.main.route;
                        return AssistantLayer(
                          visible: visible,
                          keyboardOpen: isKeyboardOpen,
                          adShowing: visible && ref.watch(hasActiveAdProvider),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Visibility(
                      visible: !isKeyboardOpen,
                      maintainState: true,
                      child: const DefyxNavBar(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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

final routeInformationProvider =
    ChangeNotifierProvider<GoRouteInformationProvider>(
      (ref) => ref.watch(routerProvider).routeInformationProvider,
    );

/// What [currentRouteProvider] is in the app: the router's location.
final currentRouteOverride = currentRouteProvider.overrideWith(
  (ref) => ref.watch(routeInformationProvider).value.uri.toString(),
);
