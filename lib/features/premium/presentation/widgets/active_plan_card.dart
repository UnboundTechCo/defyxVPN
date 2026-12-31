import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/premium/application/account_plans_provider.dart';
import 'package:defyx_vpn/features/premium/domain/account_plan.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_usage_bars.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show DateFormat;

/// One plan on the account page: its name, when it ends, its devices and
/// locations, and what is left of it.
class ActivePlanCard extends ConsumerWidget {
  const ActivePlanCard({super.key, required this.plan});

  final AccountPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(12.r);
    final id = plan.subscriptionId;
    final usage = id == null ? null : ref.watch(planUsageProvider(id));
    void refresh() {
      if (id != null) ref.invalidate(planUsageProvider(id));
    }

    final devices = usage?.valueOrNull?.devices;
    final facts = [
      if (devices != null) l10n.premiumDeviceCount(devices),
      if (plan.locations > 0) l10n.accountPlanLocations(plan.locations),
    ];

    // On TV each card takes the focus, so the remote can scroll to it; OK
    // asks for its usage again.
    return TvFocusable(
      enabled: TvSupport.isTv,
      onTap: refresh,
      borderRadius: radius,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: radius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              plan.name,
              style: _style(
                18.sp,
              ).copyWith(fontWeight: FontWeight.w700, color: Colors.black),
            ),
            if (plan.expiresAt case final ends?) ...[
              SizedBox(height: 4.h),
              Text(
                l10n.accountPlanValidUntil(_date(context, ends)),
                style: _style(15.sp),
              ),
            ],
            if (facts.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(facts.join(' · '), style: _style(15.sp)),
            ],
            if (usage != null) ...[
              SizedBox(height: 16.h),
              PlanUsageBars(usage: usage, onRetry: refresh),
            ],
          ],
        ),
      ),
    );
  }

  /// With the digits the rest of the card has, in Persian too.
  static String _date(BuildContext context, DateTime date) => (DateFormat.yMMMd(
    Localizations.localeOf(context).toString(),
  )..useNativeDigits = false).format(date);

  static TextStyle _style(double size) => TextStyle(
    fontSize: size,
    fontFamily: AppTheme.fontFamily,
    color: const Color(0xFF575757),
    height: 1.3,
  );
}
