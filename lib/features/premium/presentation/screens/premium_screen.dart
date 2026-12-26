import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/account_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/plans_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/support_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/wallet_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_switcher.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_tab_bar.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  /// Back to the screen it was opened over (Preferences), or to the Premium
  /// page, which it is opened from otherwise.
  static void _back(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(DefyxVPNRoutes.premium.route);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(premiumTabProvider);

    final screen = Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              // Where the other pages' headers are. The arrow has 9 of space
              // around it in its icon, so it starts at the page's margin.
              padding: EdgeInsets.fromLTRB(
                14.w,
                PremiumLandingScreen.headerTop,
                14.w,
                16.h,
              ),
              child: PremiumHeader(
                title: AppLocalizations.of(context).premiumTitle,
                // The nav bar is hidden here, so on TV focus starts on
                // the back button.
                leading: TvFocusable(
                  onTap: () => _back(context),
                  autofocus: TvSupport.isTv,
                  behavior: HitTestBehavior.deferToChild,
                  borderRadius: BorderRadius.circular(12.r),
                  child: AppIcons.arrowLeft(
                    width: 50.w,
                    height: 50.h,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFFFFC927),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            // Tab bar
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 25.h),
                    Center(
                      child: PremiumTabBar(
                        ref: ref,
                        selectedTab: selectedTab,
                        onTabChanged: (tab) {
                          ref.read(premiumTabProvider.notifier).state = tab;
                        },
                      ),
                    ),
                    Expanded(
                      child: PremiumSwitcher(
                        child: _buildTabContent(selectedTab),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightSystemBarIcons,
      child: screen,
    );
  }

  Widget _buildTabContent(PremiumTab tab) {
    switch (tab) {
      case PremiumTab.account:
        return const AccountScreen();
      case PremiumTab.plans:
        return const PlansScreen();
      case PremiumTab.wallet:
        return const WalletScreen();
      case PremiumTab.support:
        return const SupportScreen();
    }
  }
}
