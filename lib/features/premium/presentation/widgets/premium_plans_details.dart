import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/dashed_divider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/features/premium/data/plans_price.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

class PremiumPlanDetails extends StatefulWidget {
  final PlansResponse plan;
  final WidgetRef ref;
  final VoidCallback onPaymentSuccess;

  /// Back to the list of plans.
  final VoidCallback onBack;

  const PremiumPlanDetails({
    super.key,
    required this.plan,
    required this.ref,
    required this.onPaymentSuccess,
    required this.onBack,
  });

  @override
  State<PremiumPlanDetails> createState() => _PremiumPlanDetailsState();
}

class _PremiumPlanDetailsState extends State<PremiumPlanDetails> {
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                plan.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24.h),
              _buildPlanDetails(plan),
              SizedBox(height: 24.h),
              AppButton(
                label: AppLocalizations.of(context).payNow,
                onPressed: _handlePayNow,
                variant: AppButtonVariant.blue,
                round: AppButtonRound.circle,
                size: AppButtonSize.medium,
                isLoading: _isLoading,
              ),
              SizedBox(height: 10.h),
              AppButton(
                label: AppLocalizations.of(context).back,
                onPressed: widget.onBack,
                variant: AppButtonVariant.secondary,
                round: AppButtonRound.circle,
                size: AppButtonSize.small,
                isDisabled: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanDetails(PlansResponse plan) {
    return FutureBuilder<String>(
      future: calculateInternationalPrice(plan),
      builder: (context, snapshot) {
        final price = snapshot.data ?? plan.price.toStringAsFixed(2);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).whatYoullGet,
              style: TextStyle(
                color: const Color(0xFFA9A9AA),
                fontSize: 30.sp,
                fontWeight: FontWeight.w300,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              plan.description,
              style: TextStyle(color: const Color(0xFF575757), fontSize: 18.sp),
            ),
            SizedBox(height: 20.h),
            DashedDivider(
              color: const Color(0xFFA9A9AA),
              thickness: 1,
              dashWidth: 6,
              dashSpace: 4,
            ),
            SizedBox(height: 20.h),
            Row(
              // mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context).creditsPrice(price),
                  style: TextStyle(
                    color: const Color(0xFF4CAF7F),
                    fontSize: 34.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  '/ ',
                  style: TextStyle(
                    color: const Color(0xFF515151),
                    fontSize: 20.sp,
                  ),
                ),
                Text(
                  '${(plan.durationDays / 30).round()}',
                  style: TextStyle(
                    color: const Color(0xFF515151),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  ' ${AppLocalizations.of(context).months}',
                  style: TextStyle(
                    color: const Color(0xFF515151),
                    fontSize: 20.sp,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _handlePayNow() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final auth = await widget.ref.read(authProvider.future);
      if (!auth.isLoggedIn) {
        final registered = await Register(ref: widget.ref).guestModeLogin();
        if (!registered) {
          return;
        }
      }
      final premiumService = await widget.ref.watch(
        premiumApiServiceProvider.future,
      );

      final String currentTimeZone = (await FlutterTimezone.getLocalTimezone())
          .identifier
          .toLowerCase();

      await premiumService.subscribeToPlan(widget.plan.id, currentTimeZone);
      if (!mounted) return;
      ToastUtil.showToast(
        AppLocalizations.of(context).subscriptionSuccess,
        keepOnPageChange: true,
      );
      widget.onPaymentSuccess();
    } catch (error) {
      ToastUtil.showToast(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
