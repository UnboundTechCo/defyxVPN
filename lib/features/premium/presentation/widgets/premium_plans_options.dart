import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plan_row.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';

/// The Premium plans to choose from. When they don't load, it says so and
/// its button tries again.
class PremiumPlanSelect extends ConsumerWidget {
  final VoidCallback navigateToDetails;

  const PremiumPlanSelect({super.key, required this.navigateToDetails});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedPlan = ref.watch(selectedPlanProvider);
    final request = ref.watch(plansProvider);
    // Plans already on the page stay while they load anew.
    final plans = request.valueOrNull ?? const [];
    final failed = plans.isEmpty && !request.isLoading;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      child: Column(
        children: [
          Text(
            l10n.selectPlanDuration,
            style: TextStyle(
              color: Colors.black,
              fontSize: 30.sp,
              fontWeight: FontWeight.w300,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          for (final plan in plans)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: PremiumPlanRow(plan: plan, selected: selectedPlan == plan),
            ),
          if (failed)
            Text(
              l10n.premiumPlansLoadFailed,
              style: TextStyle(color: Colors.grey[700], fontSize: 16.sp),
              textAlign: TextAlign.center,
            )
          else if (plans.isEmpty)
            const Center(child: CircularProgressIndicator()),
          SizedBox(height: 32.h),
          AppButton(
            label: failed ? l10n.premiumPlansRetry : l10n.choose,
            onPressed: failed
                ? () => ref.invalidate(plansProvider)
                : navigateToDetails,
            variant: AppButtonVariant.outline,
            round: AppButtonRound.circle,
            size: AppButtonSize.medium,
            // While the plans load, only their list shows a spinner.
            isDisabled: !failed && (selectedPlan == null || request.isLoading),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
