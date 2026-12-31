import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/dpad_move_keys.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_handle.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_title.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_trailing.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A settings row. With a remote it is a single focus stop: OK runs the same
/// action as a tap (toggle or open). Draggable rows can also be moved with the
/// D-pad: holding OK starts the move mode, Up/Down move the row, OK ends it.
class SettingsItemWidget extends StatelessWidget {
  final SettingsItem item;
  final VoidCallback? onToggle;
  final Function(String)? onNavigate;
  final bool isDraggable;
  final bool isLastItem;
  final bool showDragHandle;
  final int? dragIndex;
  final bool showSeparator;

  /// Focus node owned by the parent, so focus survives the row being rebuilt.
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;

  /// Called when OK is held on the row. Starts the D-pad move mode.
  final VoidCallback? onSelectLongPress;

  /// Whether the row is being moved with the D-pad.
  final bool isMoving;

  /// Moves the row by -1 (up) or +1 (down) while [isMoving].
  final ValueChanged<int>? onMove;

  /// Ends the move mode.
  final VoidCallback? onMoveEnd;

  /// A short D-pad hint shown next to the switch (e.g. how to reorder).
  final String? dpadHint;

  /// Shown instead of the item's title (e.g. a plan location's country).
  final String? titleOverride;

  /// A small second line under the title (seller, days left…).
  final String? caption;

  /// Leaves out the premium/market icons and the info icon, for rows inside
  /// a plan whose header already shows them.
  final bool compact;

  /// Extra space before the row's content, for rows inside a plan.
  final double indent;

  /// Shown before the title, e.g. a location's flag.
  final Widget? leading;

  const SettingsItemWidget({
    super.key,
    required this.item,
    this.onToggle,
    this.onNavigate,
    this.isDraggable = false,
    this.isLastItem = false,
    this.showDragHandle = false,
    this.dragIndex,
    this.showSeparator = false,
    this.focusNode,
    this.onFocusChange,
    this.onSelectLongPress,
    this.isMoving = false,
    this.onMove,
    this.onMoveEnd,
    this.dpadHint,
    this.titleOverride,
    this.caption,
    this.compact = false,
    this.indent = 0,
    this.leading,
  });

  void _handleTap() {
    if (item.itemType == SettingsItemType.navigation &&
        item.navigationRoute != null) {
      onNavigate?.call(item.navigationRoute!);
    } else {
      onToggle?.call();
    }
  }

  KeyEventResult _handleMoveKeys(FocusNode node, KeyEvent event) =>
      handleDpadMoveKeys(
        event,
        isMoving: isMoving,
        onMove: onMove,
        onMoveEnd: onMoveEnd,
      );

  @override
  Widget build(BuildContext context) {
    Widget rowContent = Row(
      children: [
        if (showDragHandle && dragIndex != null)
          SettingsItemDragHandle(
            index: dragIndex!,
            isMoving: isMoving,
            isAccessible: item.isAccessible,
          )
        else if (item.showLeftIcon)
          const SettingsItemLeftIcon(),
        Expanded(
          child: SettingsItemTitle(
            item: item,
            titleOverride: titleOverride,
            caption: caption,
            compact: compact,
            leading: leading,
          ),
        ),
        if (dpadHint != null)
          Expanded(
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
        // Long titles (full country names) stop short of the switch.
        if (compact) SizedBox(width: 8.w),
        SettingsItemTrailing(item: item, onToggle: onToggle),
      ],
    );

    Widget content = Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.identity(),
          padding: EdgeInsetsDirectional.fromSTEB(
            12.w + indent,
            8.h,
            12.w,
            8.h,
          ),
          margin: EdgeInsets.symmetric(vertical: 2.h),
          decoration: isMoving
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  color: TvFocusable.focusRingColor.withValues(alpha: 0.18),
                )
              : isDraggable
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  color: Colors.transparent,
                )
              : null,
          child: Opacity(opacity: 1.0, child: rowContent),
        ),
        if (!isLastItem && showSeparator)
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.05),
            margin: EdgeInsets.symmetric(vertical: 2.h),
          ),
      ],
    );

    final isSwitch = item.itemType != SettingsItemType.navigation;
    // To a screen reader the row is the switch, named by its title.
    return Semantics(
      toggled: isSwitch ? item.isEnabled : null,
      enabled: isSwitch && !item.isAccessible ? false : null,
      child: TvFocusable(
        focusNode: focusNode,
        onTap: _handleTap,
        onSelectLongPress: onSelectLongPress,
        onKeyEvent: _handleMoveKeys,
        onFocusChange: onFocusChange,
        borderRadius: BorderRadius.circular(8.r),
        child: content,
      ),
    );
  }
}
