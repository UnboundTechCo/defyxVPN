import 'dart:io';

import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PremiumTabBar extends StatefulWidget {
  final WidgetRef ref;
  final PremiumTab selectedTab;
  final Function(PremiumTab) onTabChanged;

  const PremiumTabBar({
    super.key,
    required this.ref,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  State<PremiumTabBar> createState() => _PremiumTabBarState();
}

class _PremiumTabBarState extends State<PremiumTabBar> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isApple = Platform.isIOS || Platform.isMacOS;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTabButton(
              AppIconPaths.userPath,
              l10n.premiumTabAccount,
              PremiumTab.account,
              false,
            ),
            if (isApple) ...[
              SizedBox(width: 24.w),
              _buildTabButton(
                AppIconPaths.plansPath,
                l10n.premiumTabPlans,
                PremiumTab.plans,
                false,
              ),
              SizedBox(width: 24.w),
              _buildTabButton(
                AppIconPaths.walletPath,
                l10n.premiumTabWallet,
                PremiumTab.wallet,
                false,
              ),
              // SizedBox(width: 24.w),
              // _buildTabButton(
              //   AppIconPaths.supportPath,
              //   l10n.premiumTabSupport,
              //   PremiumTab.support,
              //   false,
              // ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(
    String path,
    String label,
    PremiumTab tab,
    bool isDisabled,
  ) {
    final isSelected = widget.selectedTab == tab;
    return Opacity(
      opacity: isDisabled ? 0.5 : 1.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TvFocusable(
            onTap: () => widget.onTabChanged(tab),
            enabled: !isDisabled,
            behavior: HitTestBehavior.deferToChild,
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                color: isSelected
                    ? const Color(0xFF21AD86)
                    : const Color(0xFFEAEBEB),
              ),
              child: Center(
                child: SvgPicture.asset(
                  path,
                  width: 24.w,
                  height: 24.h,
                  colorFilter: isSelected
                      ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                      : const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                ),
              ),
            ),
          ),
          SizedBox(height: 9.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.black,
              fontSize: 10.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
