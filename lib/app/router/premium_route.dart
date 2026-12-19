import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The Premium page, outside the shell: pushed over the current screen it
/// covers it and the nav bar, and closing it pops back there. Reached with
/// `go` (e.g. back from the marketplace) it stands alone and closes to Home.
GoRoute premiumRoute() => GoRoute(
  path: DefyxVPNRoutes.premium.route,
  pageBuilder: (context, state) =>
      overlayPage(key: state.pageKey, child: const PremiumLandingScreen()),
);

/// A page that slides up over everything and back down when it closes.
CustomTransitionPage<void> overlayPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.fastOutSlowIn,
        reverseCurve: Curves.fastOutSlowIn.flipped,
      );
      return SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}
