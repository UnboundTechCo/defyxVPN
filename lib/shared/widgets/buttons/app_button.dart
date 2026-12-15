import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_palette.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_size.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// The enums were declared here; AppButton's users keep this import.
export 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final AppButtonRound? round;
  final double? width;
  final bool autofocus;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isDisabled = false,
    this.width = double.infinity,
    this.round,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = AppButtonMetrics.of(size);
    final palette = AppButtonPalette(variant, isDisabled: isDisabled);

    return SizedBox(
      height: config.height,
      width: width,
      child: ElevatedButton(
        autofocus: autofocus,
        onPressed: isDisabled || isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: EdgeInsets.symmetric(vertical: config.verticalPadding),
          elevation: 0,
          backgroundColor: palette.background,
          disabledBackgroundColor: palette.background,
          foregroundColor: palette.text,
          disabledForegroundColor: palette.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppButtonMetrics.radiusOf(round).r,
            ),
            side: BorderSide(color: palette.border, width: 1),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isLoading
              ? SizedBox(
                  key: const ValueKey('loader'),
                  height: config.loaderSize,
                  width: config.loaderSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(palette.loader),
                  ),
                )
              : Text(
                  label,
                  key: const ValueKey('text'),
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: config.fontSize,
                    fontWeight: config.fontWeight,
                    color: palette.text,
                    height: 1,
                  ),
                ),
        ),
      ),
    );
  }
}
