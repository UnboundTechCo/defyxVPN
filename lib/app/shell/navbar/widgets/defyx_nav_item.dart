import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One tab of the nav bar (Figma "NavMenu v2"): an icon whose selected
/// state is a grey circle, or with [label] a pill that shows the label next
/// to the icon (the VPN tab). [outlined] draws the selected state as an
/// outline, while the quick menu is open over the screen.
class DefyxNavItem extends StatelessWidget {
  final AppScreen screen;
  final String icon;
  final AppScreen current;
  final VoidCallback onTap;
  final bool isLoading;
  final FocusNode? focusNode;
  final String? label;
  final bool outlined;

  /// The width an icon tab takes in the bar; its selected circle is a
  /// little wider and reaches past it.
  static const double slotWidth = 46;
  static const double pillWidth = 85;
  static const double _circle = 48;
  static const double _iconSize = 20;
  static const Color _selectedColor = Color(0xFF696969);
  static const Color _idleColor = Color(0xFF9A9999);

  const DefyxNavItem({
    super.key,
    required this.screen,
    required this.icon,
    required this.current,
    required this.onTap,
    this.isLoading = false,
    this.focusNode,
    this.label,
    this.outlined = false,
  });

  bool get isSelected => current == screen;

  @override
  Widget build(BuildContext context) {
    final color = isSelected && !outlined ? Colors.white : _idleColor;
    final pill = label != null;
    final radius = BorderRadius.circular(29.r);
    final background = Container(
      width: pill ? pillWidth.w : _circle.w,
      height: _circle.w,
      decoration: BoxDecoration(
        color: isSelected && !outlined ? _selectedColor : Colors.transparent,
        border: isSelected && outlined
            ? Border.all(color: _selectedColor, width: 2)
            : null,
        borderRadius: pill ? radius : null,
        shape: pill ? BoxShape.rectangle : BoxShape.circle,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _icon(color),
          if (pill) ...[
            SizedBox(width: 10.w),
            Text(
              label!,
              maxLines: 1,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                color: color,
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
    final tab = TvFocusable(
      focusNode: focusNode,
      onTap: onTap,
      shape: pill ? BoxShape.rectangle : BoxShape.circle,
      borderRadius: pill ? radius : null,
      child: Semantics(selected: isSelected, child: background),
    );
    if (pill) return tab;
    return SizedBox(
      width: slotWidth.w,
      height: _circle.w,
      child: OverflowBox(maxWidth: _circle.w, child: tab),
    );
  }

  Widget _icon(Color color) {
    if (isLoading) {
      return SizedBox.square(
        dimension: _iconSize.w,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    }
    return SvgPicture.asset(
      'assets/icons/$icon.svg',
      width: _iconSize.w,
      height: _iconSize.w,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
