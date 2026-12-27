import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/premium_events.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_entrance.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_explore_button.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_content.dart';
import 'package:defyx_vpn/shared/widgets/pull_down_to_close.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The Premium page before the marketplace: what Premium offers, and a
/// button pinned to the bottom into the marketplace, for every user: to its
/// plans, or to the account for users who have Premium. It opens full
/// screen over the current screen and its nav bar; the ×, Back and pulling
/// it down from its top return to that screen. Its title sits where the
/// other pages' headers do ([headerTop] under the status bar).
class PremiumLandingScreen extends ConsumerStatefulWidget {
  const PremiumLandingScreen({super.key});

  static const lockImagePath = PremiumLandingContent.lockImagePath;

  static const _gradientTop = Color(0xFF5E8F82);

  /// Under the status bar, where the Home, Preferences and Speed Test
  /// headers start.
  static double get headerTop => 45.h;

  /// Back to the screen it was opened over, or Home when it was reached on
  /// its own (e.g. back from the marketplace).
  static void close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(DefyxVPNRoutes.main.route);
    }
  }

  @override
  ConsumerState<PremiumLandingScreen> createState() =>
      _PremiumLandingScreenState();
}

class _PremiumLandingScreenState extends ConsumerState<PremiumLandingScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final hasPremium = ref.read(premiumStatusProvider) ?? false;
    ref.read(premiumEventsProvider).opened(hasPremium: hasPremium);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The marketplace on [tab]. Its plans open signed in or not: the list is
  /// public, and paying for one signs a signed-out user in as a guest first.
  void _openMarketplace(PremiumTab tab) {
    ref.read(premiumTabProvider.notifier).state = tab;
    context.go(DefyxVPNRoutes.premiumMarketplace.route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = ref.watch(authProvider).valueOrNull?.isLoggedIn ?? false;
    final hasPremium = ref.watch(premiumStatusProvider) ?? false;
    final side = 24.w;
    final insets = MediaQuery.paddingOf(context);
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) PremiumLandingScreen.close(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.topGradient,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                PremiumLandingScreen._gradientTop,
                AppColors.topGradient,
              ],
              stops: [0, 0.5],
            ),
          ),
          // The content scrolls under the status bar, as designed; the
          // button keeps clear of the home bar.
          child: Stack(
            children: [
              Positioned.fill(
                child: PullDownToClose(
                  onClose: () => PremiumLandingScreen.close(context),
                  child: SingleChildScrollView(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      side + insets.left,
                      insets.top + PremiumLandingScreen.headerTop,
                      side + insets.right,
                      insets.bottom + PremiumExploreButton.clearance,
                    ),
                    child: PremiumLandingContent(
                      scroll: _scroll,
                      hasPremium: hasPremium,
                      onClose: () => PremiumLandingScreen.close(context),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: side + insets.left,
                right: side + insets.right,
                bottom: insets.bottom + PremiumExploreButton.bottomGap,
                child: PremiumEntrance(
                  order: 2,
                  rise: 32,
                  child: PremiumExploreButton(
                    label: hasPremium
                        ? l10n.premiumUserArea
                        : isLoggedIn
                        ? l10n.premiumLetsExplore
                        : l10n.premiumUnlockAccess,
                    onTap: () => _openMarketplace(
                      hasPremium ? PremiumTab.account : PremiumTab.plans,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
