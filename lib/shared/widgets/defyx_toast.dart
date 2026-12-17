import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A button at the end of a [DefyxToast], such as "Retry" or "Yes!".
class DefyxToastAction {
  const DefyxToastAction({
    required this.label,
    required this.onTap,
    this.color = DefyxToast.actionColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
}

/// The app's toast (Figma "NavMenu v2 - Toast" and "Toast with Action"): a
/// dark card at the top with a yellow info icon, the message and, if any,
/// [actions] stacked at the end.
class DefyxToast extends StatelessWidget {
  const DefyxToast({super.key, required this.message, this.actions = const []});

  final String message;
  final List<DefyxToastAction> actions;

  static const Color actionColor = Color(0xFF00ED88);
  static const Color secondaryActionColor = Color(0xFFA0BCB9);
  static const Color _background = Color(0xF2242C32);
  static const Color _iconBackground = Color(0xFF303746);
  static const Color _textColor = Color(0xFFC8C5C5);

  @override
  Widget build(BuildContext context) {
    // Icon and buttons keep their places in right-to-left languages; only
    // the message follows the language.
    final textDirection = Directionality.of(context);
    final toast = Container(
      constraints: BoxConstraints(maxWidth: 345.w),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(7.r),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -74.w,
            top: -65.w,
            child: SvgPicture.asset(
              'assets/icons/story_toast_glow.svg',
              width: 212.w,
              height: 212.w,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                    color: _iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/story_toast_info.svg',
                    width: 24.w,
                    height: 24.w,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(
                    message,
                    textDirection: textDirection,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: _textColor,
                      fontSize: 15.sp,
                      height: 20 / 15,
                    ),
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  SizedBox(width: 16.w),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final a in actions) _ActionButton(a, textDirection),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return Directionality(textDirection: TextDirection.ltr, child: toast);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action, this.textDirection);

  final DefyxToastAction action;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(100.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Text(
          action.label.toUpperCase(),
          textDirection: textDirection,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: action.color,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.32,
            height: 20 / 12,
          ),
        ),
      ),
    );
  }
}
