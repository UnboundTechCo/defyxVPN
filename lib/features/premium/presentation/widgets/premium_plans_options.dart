import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_entrance.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plan_row.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';

class PremiumPlanSelect extends ConsumerWidget {
  final VoidCallback navigateToDetails;

  const PremiumPlanSelect({super.key, required this.navigateToDetails});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedPlan = ref.watch(selectedPlanProvider);

    final planIsSelected = selectedPlan != null;

    final plans = ref.watch(plansProvider);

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
          plans.when(
            data: (data) => Column(
              children: [
                for (final (i, plan) in data.indexed)
                  PremiumEntrance(
                    order: i,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: PremiumPlanRow(
                        plan: plan,
                        selected: selectedPlan == plan,
                      ),
                    ),
                  ),
              ],
            ),
            loading: () {
              return const Center(child: CircularProgressIndicator());
            },
            error: (error, stackTrace) =>
                Center(child: Text('${l10n.error}: $error')),
          ),
          SizedBox(height: 32.h),
          AppButton(
            label: l10n.choose,
            onPressed: navigateToDetails,
            variant: AppButtonVariant.outline,
            round: AppButtonRound.circle,
            size: AppButtonSize.medium,
            // While the plans load, only their list shows a spinner.
            isDisabled: !planIsSelected || plans.isLoading,
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
