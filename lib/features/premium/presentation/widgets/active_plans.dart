import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_loading.dart';
import 'package:defyx_vpn/features/premium/application/account_plans_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/domain/account_plan.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/active_plan_card.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_account_parts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The account's active plans, on the account page. Just after signing in
/// they are still on their way: it waits for them before it says that there
/// are none.
class ActivePlans extends ConsumerWidget {
  const ActivePlans({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final content = _content(
      ref
          .watch(accountPlansProvider)
          ?.where((plan) => plan.isActiveAt(now))
          .toList(),
      loading: ref.watch(flowlineLoadingProvider),
    );
    if (content == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: content,
    );
  }

  /// Null while nothing is known, as before the first flowline.
  Widget? _content(List<AccountPlan>? plans, {required bool loading}) {
    if (plans != null && plans.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, plan) in plans.indexed) ...[
            if (index > 0) SizedBox(height: 12.h),
            ActivePlanCard(key: ValueKey(plan.key), plan: plan),
          ],
        ],
      );
    }
    if (loading) {
      return Center(
        child: SizedBox.square(
          dimension: 24.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFF7F7F7F),
          ),
        ),
      );
    }
    return plans == null ? null : const _NoActivePlan();
  }
}

/// "No active plan found.", and the way to the plans.
class _NoActivePlan extends ConsumerWidget {
  const _NoActivePlan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8.w,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.accountNoActivePlan,
          style: TextStyle(
            fontSize: 17.sp,
            fontFamily: AppTheme.fontFamily,
            color: const Color(0xFF454545),
            height: 1.3,
          ),
        ),
        AccountLink(
          label: l10n.accountSeePlans,
          color: const Color(0xFF1F4D3F),
          onTap: () =>
              ref.read(premiumTabProvider.notifier).state = PremiumTab.plans,
        ),
      ],
    );
  }
}
