import 'dart:io';

import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/modules/core/vpn_bridge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:defyx_vpn/shared/services/crash_reporting_service.dart';

import '../../modules/main/presentation/screens/main_screen.dart';
import '../../modules/splash/presentation/splash_screen.dart';
import '../../modules/settings/presentation/screens/settings_screen.dart';
import '../../modules/settings/presentation/screens/split_tunnel_screen.dart';
import '../../modules/speed_test/presentation/screens/speed_test_screen.dart';
import '../../modules/premium/presentation/screens/premium_landing_screen.dart';
import '../../modules/premium/presentation/screens/premium_screen.dart';
import '../../shared/layout/navbar/defyx_navbar.dart';
import 'dpad_shell_page.dart';

enum SlideDirection { leftToRight, rightToLeft }

enum DefyxVPNRoutes {
  splash("/splash"),
  main("/main"),
  settings("/settings"),
  speedTest("/speedTest"),
  premium("/premium"),
  premiumMarketplace("/premium/marketplace"),
  splitTunnel("/settings/split_tunnel");

  final String route;
  const DefyxVPNRoutes(this.route);

  @override
  String toString() => name;
}

Widget _buildSlideTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
  SlideDirection direction,
) {
  const curve = Curves.fastOutSlowIn;

  final Offset beginOffset, endOffset;
  if (direction == SlideDirection.rightToLeft) {
    beginOffset = const Offset(1.0, 0.0);
    endOffset = const Offset(-1.0, 0.0);
  } else {
    beginOffset = const Offset(-1.0, 0.0);
    endOffset = const Offset(1.0, 0.0);
  }

  final slideAnimation = animation.drive(
    Tween(begin: beginOffset, end: Offset.zero).chain(CurveTween(curve: curve)),
  );

  final slideOutAnimation = secondaryAnimation.drive(
    Tween(begin: Offset.zero, end: endOffset).chain(CurveTween(curve: curve)),
  );

  final fadeAnimation = animation.drive(
    Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve)),
  );

  final fadeOutAnimation = secondaryAnimation.drive(
    Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: curve)),
  );

  return Stack(
    children: [
      Transform.translate(
        offset: slideOutAnimation.value,
        child: Opacity(
          opacity: fadeOutAnimation.value,
          child: const SizedBox.shrink(),
        ),
      ),
      Transform.translate(
        offset: slideAnimation.value,
        child: Opacity(opacity: fadeAnimation.value, child: child),
      ),
    ],
  );
}

CustomTransitionPage<void> _createPageAnimation(
  Widget child,
  LocalKey key,
  SlideDirection direction,
) {
  // DpadShellPage lets D-pad focus move from the page to the nav bar.
  return DpadShellPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _buildSlideTransition(
          context,
          animation,
          secondaryAnimation,
          child,
          direction,
        ),
  );
}

/// Makes the system Back button step back through the app instead of closing
/// it: Settings, Speed Test and Premium go Home, the Premium marketplace goes
/// to Premium and Split Tunnel goes to Settings. Home leaves the app only on a
/// second Back press shortly after the first, which shows an exit hint
/// instead.
///
/// The top-level screens are opened with `go`, so there is no route to pop;
/// go_router then asks the shell's route, which honors this [PopScope].
/// Screens pushed on top (e.g. Split Tunnel via `push`) still pop normally.
class _ShellBackHandler extends StatefulWidget {
  const _ShellBackHandler({required this.child});

  final Widget child;

  @override
  State<_ShellBackHandler> createState() => _ShellBackHandlerState();
}

class _ShellBackHandlerState extends State<_ShellBackHandler> {
  static const Duration _exitWindow = Duration(seconds: 2);

  DateTime? _lastExitAttempt;

  static String? _parentOf(String path) {
    if (path == DefyxVPNRoutes.main.route) return null;
    if (path == DefyxVPNRoutes.premiumMarketplace.route) {
      return DefyxVPNRoutes.premium.route;
    }
    if (path.startsWith('${DefyxVPNRoutes.settings.route}/')) {
      return DefyxVPNRoutes.settings.route;
    }
    return DefyxVPNRoutes.main.route;
  }

  @override
  Widget build(BuildContext context) {
    final parent = _parentOf(GoRouterState.of(context).uri.path);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (parent != null) {
          context.go(parent);
        } else {
          _confirmExit();
        }
      },
      child: widget.child,
    );
  }

  /// Android: to the background rather than closed. Closing threw away the
  /// Flutter side, and with it the ad shown at the connect tap; reopening
  /// while connected could not get it back. Elsewhere (and if that fails):
  /// close as before.
  Future<void> _leaveApp() async {
    if (Platform.isAndroid) {
      try {
        await VpnBridge().moveToBackground();
        return;
      } catch (e) {
        debugPrint('moveToBackground failed: $e');
      }
    }
    SystemNavigator.pop();
  }

  void _confirmExit() {
    final now = DateTime.now();
    final last = _lastExitAttempt;
    if (last != null && now.difference(last) < _exitWindow) {
      _leaveApp();
      return;
    }
    _lastExitAttempt = now;
    ToastUtil.showToast(
      AppLocalizations.of(context).pressBackAgainToExit,
      duration: _exitWindow,
    );
  }
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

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

/// go_router's popRoute force-unwraps the ShellRoute's navigator
/// (`_findCurrentNavigator`, still so upstream), which isn't built yet just
/// after a route change. A back press then threw "Null check operator used
/// on a null value". It counts as handled instead (so the app stays open);
/// the next press works.
class SafeBackButtonDispatcher extends RootBackButtonDispatcher {
  @override
  Future<bool> didPopRoute() async {
    try {
      return await super.didPopRoute();
    } catch (e, stack) {
      debugPrint('Back press failed: $e');
      CrashReportingService().recordError(
        e,
        stack,
        reason: 'Back press failed (go_router popRoute)',
      );
      return true;
    }
  }
}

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
          return _ShellBackHandler(
            child: Scaffold(
              extendBody: true,
              body: Stack(
                children: [
                  child,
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
            pageBuilder: (context, state) => _createPageAnimation(
              const MainScreen(),
              state.pageKey,
              SlideDirection.leftToRight,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.settings.route,
            pageBuilder: (context, state) => _createPageAnimation(
              const SettingsScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.splitTunnel.route,
            pageBuilder: (context, state) => _createPageAnimation(
              const SplitTunnelScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.speedTest.route,
            pageBuilder: (context, state) => _createPageAnimation(
              const SpeedTestScreen(),
              state.pageKey,
              SlideDirection.leftToRight,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.premium.route,
            pageBuilder: (context, state) => _createPageAnimation(
              const PremiumLandingScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
          GoRoute(
            path: DefyxVPNRoutes.premiumMarketplace.route,
            pageBuilder: (context, state) => _createPageAnimation(
              const PremiumScreen(),
              state.pageKey,
              SlideDirection.rightToLeft,
            ),
          ),
        ],
      ),
    ],
  );
});

final routeInformationProvider =
    ChangeNotifierProvider<GoRouteInformationProvider>(
      (ref) => ref.watch(routerProvider).routeInformationProvider,
    );

final currentRouteProvider = Provider(
  (ref) => ref.watch(routeInformationProvider).value.uri.toString(),
);
