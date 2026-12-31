import 'dart:ui' show lerpDouble;

import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/shared/widgets/tinted_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One tab of the nav bar (Figma "NavMenu v2"): an icon whose selected
/// state is a grey circle, or with [label] a pill that shows the label next
/// to the icon (the VPN tab). [outlined] draws the selected state as an
/// outline, while the quick menu is open over the screen.
///
/// A tab fills the width its slot in the bar gives it. An icon tab's
/// selected circle is centred in the slot, reaching past it where the slot
/// is narrower. The VPN tab is the pill as wide as its slot at [expansion]
/// 1, and folds into an icon tab, its label fading out, as [expansion] goes
/// to 0; [name] stays its name for screen readers.
class DefyxNavItem extends StatelessWidget {
  final AppScreen screen;

  /// The tab's name, for screen readers.
  final String name;
  final String icon;
  final AppScreen current;
  final VoidCallback onTap;
  final bool isLoading;
  final FocusNode? focusNode;
  final String? label;
  final bool outlined;

  /// From 0 (an icon tab) to 1 (the labelled pill); only with [label].
  final double expansion;

  /// The selected circle's diameter, before scaling.
  static const double circle = 48;
  static const double _iconSize = 20;
  static const Color _selectedColor = Color(0xFF696969);
  static const Color _idleColor = Color(0xFF9A9999);

  const DefyxNavItem({
    super.key,
    required this.screen,
    required this.name,
    required this.icon,
    required this.current,
    required this.onTap,
    this.isLoading = false,
    this.focusNode,
    this.label,
    this.outlined = false,
    this.expansion = 1,
  });

  bool get isSelected => current == screen;

  @override
  Widget build(BuildContext context) {
    final pill = label != null;
    if (!pill) return _slot(_tab(circle.w, BoxShape.circle));
    return LayoutBuilder(
      builder: (context, constraints) {
        final full = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : circle.w;
        final width = lerpDouble(circle.w, full, expansion)!;
        return _slot(_tab(width, BoxShape.rectangle));
      },
    );
  }

  /// [tab] centred in the slot, which may be narrower.
  Widget _slot(Widget tab) => SizedBox(
    height: circle.w,
    child: OverflowBox(minWidth: 0, maxWidth: double.infinity, child: tab),
  );

  Widget _tab(double width, BoxShape shape) {
    final color = isSelected && !outlined ? Colors.white : _idleColor;
    final radius = shape == BoxShape.rectangle
        ? BorderRadius.circular(circle.w / 2)
        : null;
    final background = Container(
      width: width,
      height: circle.w,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: isSelected && !outlined ? _selectedColor : Colors.transparent,
        border: isSelected && outlined
            ? Border.all(color: _selectedColor, width: 2)
            : null,
        borderRadius: radius,
        shape: shape,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [_icon(color), if (label != null) _label(color)],
      ),
    );
    return TvFocusable(
      focusNode: focusNode,
      onTap: onTap,
      shape: shape,
      borderRadius: radius,
      child: Semantics(selected: isSelected, label: name, child: background),
    );
  }

  /// The label beside the icon, as wide and as opaque as [expansion].
  Widget _label(Color color) => ExcludeSemantics(
    child: ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: expansion,
        child: Opacity(
          opacity: expansion,
          child: Padding(
            padding: EdgeInsets.only(left: 10.w),
            child: Text(
              label!,
              maxLines: 1,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                color: color,
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _icon(Color color) {
    if (isLoading) {
      return SizedBox.square(
        dimension: _iconSize.w,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    }
    return TintedSvg(
      'assets/icons/$icon.svg',
      color: color,
      width: _iconSize.w,
      height: _iconSize.w,
    );
  }
}
