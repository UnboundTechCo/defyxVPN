import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The drag handle of a draggable settings row (a move icon while it is
/// moved with the D-pad).
class SettingsItemDragHandle extends StatelessWidget {
  const SettingsItemDragHandle({
    super.key,
    required this.index,
    required this.isMoving,
    required this.isAccessible,
  });

  final int index;
  final bool isMoving;
  final bool isAccessible;

  @override
  Widget build(BuildContext context) {
    final handleColor = isMoving
        ? TvFocusable.focusRingColor
        : isAccessible
        ? Colors.grey[400]!
        : Colors.grey[600]!;
    return ReorderableDragStartListener(
      index: index,
      child: Container(
        width: 24.w,
        height: 24.h,
        margin: EdgeInsetsDirectional.only(end: 12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4.r),
          color: Colors.transparent,
        ),
        child: isMoving
            ? Icon(Icons.swap_vert, size: 24.w, color: handleColor)
            : SvgPicture.asset(
                'assets/icons/draggable_setting_indicator.svg',
                width: 24.w,
                height: 24.h,
                colorFilter: ColorFilter.mode(handleColor, BlendMode.srcIn),
                excludeFromSemantics: true,
              ),
      ),
    );
  }
}

/// The handle icon shown on rows that ask for it but can't be dragged.
class SettingsItemLeftIcon extends StatelessWidget {
  const SettingsItemLeftIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.h,
      margin: EdgeInsetsDirectional.only(end: 12.w),
      child: SvgPicture.asset(
        'assets/icons/draggable_setting_indicator.svg',
        width: 24.w,
        height: 24.h,
        colorFilter: ColorFilter.mode(Colors.grey[400]!, BlendMode.srcIn),
        excludeFromSemantics: true,
      ),
    );
  }
}
