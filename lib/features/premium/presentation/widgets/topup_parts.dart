import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Tells the user the wallet was topped up; [onContinue] runs after the
/// dialog closes from its button.
Future<void> showTopUpSuccessDialog(
  BuildContext context, {
  required VoidCallback onContinue,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: const Color(0xFF4CAF7F),
              size: 64.w,
            ),
            SizedBox(height: 16.h),
            Text(
              AppLocalizations.of(context).paymentSuccessful,
              style: TextStyle(
                color: Colors.black,
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              AppLocalizations.of(context).walletToppedUp,
              style: TextStyle(color: Colors.grey, fontSize: 18.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            AppButton(
              label: AppLocalizations.of(context).continueAction,
              onPressed: () {
                Navigator.pop(context);
                onContinue();
              },
              variant: AppButtonVariant.primary,
              size: AppButtonSize.medium,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The top-up amounts as tiles; the selected one is outlined in blue.
class TopUpAmountPicker extends StatelessWidget {
  const TopUpAmountPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<int> options;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: options.map((amount) {
            final isSelected = selected == amount;
            return TvFocusable(
              onTap: () => onSelected(amount),
              behavior: HitTestBehavior.deferToChild,
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 100.w,
                height: 80.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : Colors.grey.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  color: isSelected
                      ? const Color(0xFF2563EB).withValues(alpha: 0.1)
                      : Colors.white,
                ),
                child: Center(
                  child: Text(
                    '${amount.toInt()}',
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : Colors.black,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
