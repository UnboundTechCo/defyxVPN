import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:go_router/go_router.dart';

/// The Premium page, outside the shell: pushed over the current screen it
/// covers it and the nav bar, and closing it pops back there. Reached with
/// `go` (e.g. back from the marketplace) it stands alone and closes to Home.
/// Like a tab, it appears and goes at once, without sliding.
GoRoute premiumRoute() => GoRoute(
  path: DefyxVPNRoutes.premium.route,
  pageBuilder: (context, state) => NoTransitionPage<void>(
    key: state.pageKey,
    child: const PremiumLandingScreen(),
  ),
);
