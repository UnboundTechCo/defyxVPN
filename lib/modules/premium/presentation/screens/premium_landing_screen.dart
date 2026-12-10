import 'dart:math' as math;

import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/common/components/button.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/modules/premium/providers/premium_tab_provider.dart';
import 'package:defyx_vpn/modules/settings/providers/auth_provider.dart';
import 'package:defyx_vpn/shared/layout/navbar/defyx_navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PremiumLandingScreen extends ConsumerWidget {
  const PremiumLandingScreen({super.key});

  static const lockImagePath = 'assets/images/premium_lock.png';

  static const _gradientTop = Color(0xFF5E8F82);
  static const _headlineColor = Color(0xFFB1FCC1);
  static const _descriptionColor = Color(0xFFC0C0C0);

  void _openMarketplace(
    BuildContext context,
    WidgetRef ref, {
    required bool isLoggedIn,
  }) {
    ref.read(premiumTabProvider.notifier).state = isLoggedIn
        ? PremiumTab.plans
        : PremiumTab.account;
    context.go(DefyxVPNRoutes.premiumMarketplace.route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = ref.watch(authProvider).valueOrNull?.isLoggedIn ?? false;

    final features = [
      l10n.premiumFeatureDedicatedServers,
      l10n.premiumFeatureAdFree,
      l10n.premiumFeatureChooseLocation,
      l10n.premiumFeatureHigherSpeeds,
    ];

    return Scaffold(
      backgroundColor: AppColors.topGradient,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_gradientTop, AppColors.topGradient],
            stops: [0, 0.5],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = EdgeInsets.fromLTRB(
                24.w,
                24.h,
                24.w,
                DefyxNavBar.coveredHeight(context) + 24.h,
              );
              return SingleChildScrollView(
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - padding.vertical,
                    ),
                  ),
                  child: _buildContent(
                    context,
                    ref,
                    l10n,
                    features,
                    isLoggedIn,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<String> features,
    bool isLoggedIn,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: _PremiumHeading(title: l10n.premiumTitle)),
        SizedBox(height: 30.h),
        Center(
          child: SizedBox(
            height: 256.h,
            child: Image.asset(lockImagePath, fit: BoxFit.contain),
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          l10n.premiumLandingHeadline,
          style: TextStyle(
            color: _headlineColor,
            fontSize: 30.sp,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        Text(
          l10n.premiumLandingSubheadline,
          style: TextStyle(
            color: Colors.white,
            fontSize: 30.sp,
            fontWeight: FontWeight.w300,
            height: 1.2,
          ),
        ),
        SizedBox(height: 14.h),
        Text(
          l10n.premiumLandingDescription,
          style: TextStyle(
            color: _descriptionColor,
            fontSize: 16.sp,
            height: 1.35,
          ),
        ),
        SizedBox(height: 20.h),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: [
            for (final feature in features) _FeatureBadge(label: feature),
          ],
        ),
        SizedBox(height: 28.h),
        AppButton(
          label: isLoggedIn
              ? l10n.premiumLetsExplore
              : l10n.premiumUnlockAccess,
          variant: AppButtonVariant.secondary,
          onPressed: () =>
              _openMarketplace(context, ref, isLoggedIn: isLoggedIn),
        ),
      ],
    );
  }
}

class _PremiumHeading extends StatelessWidget {
  const _PremiumHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 40.sp,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
        PositionedDirectional(
          top: -13.h,
          start: 0,
          child: AppIcons.crown(width: 22.w, height: 22.w),
        ),
      ],
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({required this.label});

  final String label;

  static const _background = Color(0xFF354B49);
  static const _checkColor = Color(0xFF9EDDA0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(7.w, 6.h, 12.w, 6.h),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 14.sp, color: _checkColor),
          SizedBox(width: 3.w),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
