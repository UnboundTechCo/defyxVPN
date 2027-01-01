import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// A lock to lay over a card that is part of Premium. A tap anywhere on it
/// opens the Premium page.
class PremiumLock extends StatelessWidget {
  const PremiumLock({super.key, required this.name});

  static const icon = 'assets/icons/premium_lock.svg';

  /// What is locked, for screen readers.
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context).insightsPremiumOnly;
    return TvFocusable(
      onTap: () => context.push(DefyxVPNRoutes.premium.route),
      borderRadius: BorderRadius.circular(12.r),
      child: Semantics(
        label: '$name: $text',
        excludeSemantics: true,
        // A card on a low screen, as a phone on its side, has less room.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              SvgPicture.asset(icon, width: 30.w, height: 30.w),
              SizedBox(height: 11.h),
              Text(
                text.toUpperCase(),
                style: InsightsStyle.item(
                  size: 10,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
