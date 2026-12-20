import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/account_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/plans_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/support_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/wallet_screen.dart';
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
              // Where the other pages' headers are.
              padding: EdgeInsets.fromLTRB(
                24.w,
                PremiumLandingScreen.headerTop,
                24.w,
                16.h,
              ),
              child: SizedBox(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      // The nav bar is hidden here, so on TV focus starts on
                      // the back button.
                      child: TvFocusable(
                        onTap: () => context.go(DefyxVPNRoutes.premium.route),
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
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Text(
                          AppLocalizations.of(context).premiumTitle,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 40.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Positioned(
                          top: -4.h,
                          left: 0.w,
                          child: AppIcons.crown(height: 18.h, width: 18.w),
                        ),
                      ],
                    ),
                  ],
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
                    Expanded(child: _buildTabContent(selectedTab)),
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
