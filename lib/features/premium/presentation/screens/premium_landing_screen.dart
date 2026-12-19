import 'dart:math' as math;

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The Premium page before the marketplace: what Premium offers and a
/// button into the marketplace (its plans when signed in, else sign-in).
/// It opens full screen over the current screen and its nav bar; the ×
/// and Back return to that screen.
class PremiumLandingScreen extends ConsumerWidget {
  const PremiumLandingScreen({super.key});

  static const lockImagePath = 'assets/images/premium_lock.png';

  static const _gradientTop = Color(0xFF5E8F82);
  static const _headlineColor = Color(0xFFB1FCC1);
  static const _descriptionColor = Color(0xFFC0C0C0);

  /// Back to the screen it was opened over, or Home when it was reached on
  /// its own (e.g. back from the marketplace).
  static void close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(DefyxVPNRoutes.main.route);
    }
  }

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

    final canPop = context.canPop();
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close(context);
      },
      child: _buildPage(context, ref, l10n, features, isLoggedIn),
    );
  }

  Widget _buildPage(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<String> features,
    bool isLoggedIn,
  ) {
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              final padding = EdgeInsets.symmetric(
                horizontal: 24.w,
                vertical: 24.h,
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
        PremiumLandingHeader(
          title: l10n.premiumTitle,
          onClose: () => close(context),
        ),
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
            for (final feature in features) PremiumFeatureBadge(label: feature),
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
