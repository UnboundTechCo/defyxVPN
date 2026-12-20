import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// Insights is a Premium feature that everyone gets for now: a small note
/// saying so, shown to users known not to be Premium. A tap opens Premium.
class InsightsPremiumNote extends ConsumerWidget {
  const InsightsPremiumNote({super.key});

  static const crownIcon = 'assets/icons/crown.svg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(premiumStatusProvider) != false) {
      return const SizedBox.shrink();
    }
    final text = AppLocalizations.of(context).insightsPremiumFreeNow;
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TvFocusable(
          onTap: () => context.go(DefyxVPNRoutes.premium.route),
          borderRadius: BorderRadius.circular(100.r),
          child: Semantics(
            button: true,
            label: text,
            excludeSemantics: true,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: InsightsStyle.headline.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    crownIcon,
                    width: 13.w,
                    height: 13.w,
                    colorFilter: const ColorFilter.mode(
                      InsightsStyle.headline,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InsightsStyle.item(
                        color: InsightsStyle.headline,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
