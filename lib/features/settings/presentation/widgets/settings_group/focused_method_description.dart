import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// D-pad-only: the focused method's description under the list (touch
/// users get it from the row's info icon, which isn't a focus stop).
class FocusedMethodDescription extends StatelessWidget {
  const FocusedMethodDescription({
    super.key,
    required this.items,
    required this.focusedKey,
    required this.highlightMode,
  });

  final List<SettingsItem> items;

  /// An item id, or the layout key of a plan.
  final String? focusedKey;
  final FocusHighlightMode highlightMode;

  @override
  Widget build(BuildContext context) {
    final key = focusedKey;
    final focusedItem = key == null
        ? null
        : items.where((item) => item.id == key).firstOrNull ??
              items
                  .where(
                    (item) =>
                        item.planId != null &&
                        MethodLayout.planKey(item.planId!) == key,
                  )
                  .firstOrNull;
    final description = focusedItem?.description;
    final visible =
        highlightMode == FocusHighlightMode.traditional &&
        focusedItem != null &&
        focusedItem.itemType != SettingsItemType.navigation &&
        description != null &&
        description.isNotEmpty;

    return AnimatedSize(
      duration: AnimationService().adjustDuration(
        const Duration(milliseconds: 200),
      ),
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: EdgeInsets.only(top: 10.h, left: 4.w, right: 4.w),
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontFamily: AppTheme.fontFamily,
                  color: Colors.grey[300],
                ),
              ),
            ),
    );
  }
}
