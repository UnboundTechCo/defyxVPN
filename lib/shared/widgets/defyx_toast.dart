import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A button at the end of a [DefyxToast], such as "Retry" or "Yes!": its
/// [label], or its [icon], an SVG asset, with the label for screen readers.
class DefyxToastAction {
  const DefyxToastAction({
    required this.label,
    required this.onTap,
    this.color = DefyxToast.actionColor,
    this.icon,
  });

  final String label;
  final String? icon;
  final VoidCallback onTap;
  final Color color;
}

/// The app's toast (Figma "NavMenu v2 - Toast", "Toast with Action" and
/// "Toast with Feedback"): a dark card at the top with a yellow info icon,
/// the message and, if any, [actions] at the end: words stacked, icons side
/// by side. All of it follows the language: in right-to-left ones the icon
/// is on the right and the actions on the left.
class DefyxToast extends StatelessWidget {
  const DefyxToast({super.key, required this.message, this.actions = const []});

  final String message;
  final List<DefyxToastAction> actions;

  static const Color actionColor = Color(0xFF00ED88);
  static const Color secondaryActionColor = Color(0xFFA0BCB9);
  static const Color _iconActionBackground = Color(0xFF212121);
  static const Color _background = Color(0xF2242C32);
  static const Color _iconBackground = Color(0xFF303746);
  static const Color _iconBackgroundWithIcons = Color(0xFF454743);
  static const Color _textColor = Color(0xFFC8C5C5);

  @override
  Widget build(BuildContext context) {
    final iconActions =
        actions.isNotEmpty && actions.every((action) => action.icon != null);
    return Container(
      constraints: BoxConstraints(maxWidth: 345.w),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(7.r),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: -74.w,
            top: -65.w,
            child: SvgPicture.asset(
              'assets/icons/story_toast_glow.svg',
              width: 212.w,
              height: 212.w,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              20.w,
              20.w,
              iconActions ? 16.w : 20.w,
              20.w,
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: iconActions
                        ? _iconBackgroundWithIcons
                        : _iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/story_toast_info.svg',
                    width: 24.w,
                    height: 24.w,
                    excludeFromSemantics: true,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: _textColor,
                        fontSize: 15.sp,
                        height: 20 / 15,
                      ),
                    ),
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  SizedBox(width: 16.w),
                  Flex(
                    direction: iconActions ? Axis.horizontal : Axis.vertical,
                    mainAxisSize: MainAxisSize.min,
                    spacing: iconActions ? 5.w : 0,
                    children: [for (final a in actions) _ActionButton(a)],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action);

  final DefyxToastAction action;

  @override
  Widget build(BuildContext context) {
    final icon = action.icon;
    if (icon != null) {
      return Semantics(
        button: true,
        label: action.label,
        excludeSemantics: true,
        onTap: action.onTap,
        child: TvFocusable(
          onTap: action.onTap,
          shape: BoxShape.circle,
          child: Container(
            padding: EdgeInsets.all(8.w),
            decoration: const BoxDecoration(
              color: DefyxToast._iconActionBackground,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              icon,
              width: 24.w,
              height: 24.w,
              colorFilter: ColorFilter.mode(action.color, BlendMode.srcIn),
              excludeFromSemantics: true,
            ),
          ),
        ),
      );
    }
    return TvFocusable(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(100.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: Text(
          action.label.toUpperCase(),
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
