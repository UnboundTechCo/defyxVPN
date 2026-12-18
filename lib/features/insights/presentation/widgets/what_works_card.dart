import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The connection methods that connected most this week, each with its
/// success rate, and a way to the method settings.
class WhatWorksCard extends StatelessWidget {
  const WhatWorksCard({super.key, required this.methods});

  final List<MethodScore> methods;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InsightsCard(
      title: l10n.insightsWhatWorks,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final method in methods) _MethodRow(method),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InsightsLink(
              text: l10n.insightsChangeMethod,
              onTap: () => context.go(DefyxVPNRoutes.settings.route),
            ),
          ),
        ],
      ),
    );
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow(this.method);

  final MethodScore method;

  @override
  Widget build(BuildContext context) {
    final rate = method.attempts == 0
        ? 0.0
        : method.successes / method.attempts;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          SizedBox(
            width: 72.w,
            child: Text(
              method.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: InsightsStyle.item().copyWith(fontSize: 11.sp),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 8.h,
                color: InsightsStyle.bar,
                backgroundColor: InsightsStyle.barTrack,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            '${(rate * 100).round()}%',
            style: InsightsStyle.item().copyWith(fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}
