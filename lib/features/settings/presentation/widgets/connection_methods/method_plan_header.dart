import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_chevron.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_plan_title.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/dpad_move_keys.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_handle.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The row for a plan with several locations. Tapping it opens or closes
/// the locations; its switch turns the whole plan on or off. With a remote,
/// the row and the switch are separate focus stops, and holding OK on the row
/// starts moving the plan.
class MethodPlanHeader extends StatelessWidget {
  const MethodPlanHeader({
    super.key,
    required this.title,
    required this.isOn,
    required this.expanded,
    required this.onTap,
    this.caption,
    this.isPremium = false,
    this.isMarket = false,
    this.onInfo,
    this.onToggle,
    this.dragIndex,
    this.focusNode,
    this.onFocusChange,
    this.onSelectLongPress,
    this.isMoving = false,
    this.onMove,
    this.onMoveEnd,
    this.dpadHint,
    this.showSeparator = true,
  });

  final String title;

  /// A small second line: seller or features, and days left.
  final String? caption;
  final bool isPremium;
  final bool isMarket;
  final VoidCallback? onInfo;

  /// Whether the plan is switched on.
  final bool isOn;
  final VoidCallback? onToggle;
  final bool expanded;
  final VoidCallback onTap;

  /// The plan's index in its section's list, for dragging.
  final int? dragIndex;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final VoidCallback? onSelectLongPress;
  final bool isMoving;
  final ValueChanged<int>? onMove;
  final VoidCallback? onMoveEnd;
  final String? dpadHint;
  final bool showSeparator;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        if (dragIndex != null)
          SettingsItemDragHandle(
            index: dragIndex!,
            isMoving: isMoving,
            isAccessible: true,
          ),
        Expanded(
          child: MethodPlanTitle(
            title: title,
            caption: caption,
            isPremium: isPremium,
            isMarket: isMarket,
            onInfo: onInfo,
          ),
        ),
        if (dpadHint != null)
          Flexible(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(
                dpadHint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: AppTheme.fontFamily,
                  fontWeight: FontWeight.w600,
                  color: TvFocusable.focusRingColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        MethodChevron(expanded: expanded),
      ],
    );

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: EdgeInsets.symmetric(vertical: 2.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: isMoving
                ? TvFocusable.focusRingColor.withValues(alpha: 0.18)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              Expanded(
                child: TvFocusable(
                  focusNode: focusNode,
                  onTap: onTap,
                  onSelectLongPress: onSelectLongPress,
                  onKeyEvent: (node, event) => handleDpadMoveKeys(
                    event,
                    isMoving: isMoving,
                    onMove: onMove,
                    onMoveEnd: onMoveEnd,
                  ),
                  onFocusChange: onFocusChange,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Semantics(
                    expanded: expanded,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        12.w,
                        8.h,
                        8.w,
                        8.h,
                      ),
                      child: row,
                    ),
                  ),
                ),
              ),
              // Beside the row rather than inside it, so the D-pad reaches
              // it with Right (directional focus skips targets inside the
              // focused one).
              DefyxSwitch(
                semanticLabel: title,
                value: isOn,
                onChanged: onToggle == null ? null : (_) => onToggle!(),
              ),
              SizedBox(width: 12.w),
            ],
          ),
        ),
        if (showSeparator)
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.05),
            margin: EdgeInsets.symmetric(vertical: 2.h),
          ),
      ],
    );
  }
}
