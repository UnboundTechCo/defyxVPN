import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The end of a settings row: a chevron (with the subtitle) for navigation
/// rows, a switch for toggles.
class SettingsItemTrailing extends StatelessWidget {
  const SettingsItemTrailing({super.key, required this.item, this.onToggle});

  final SettingsItem item;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    if (item.itemType == SettingsItemType.navigation) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.subtitle != null)
            Text(
              item.subtitle!,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w400,
                color: Colors.grey[500],
              ),
            ),
          if (item.subtitle != null) SizedBox(width: 8.w),
          Icon(Icons.chevron_right, color: Colors.grey[400], size: 24.sp),
        ],
      );
    }

    // The row is the focus stop and toggles this switch with OK; to screen
    // readers the row is the switch.
    return ExcludeSemantics(
      child: DefyxSwitch(
        value: item.isEnabled,
        onChanged: item.isAccessible ? (_) => onToggle?.call() : null,
        enabled: item.isAccessible,
        focusable: false,
      ),
    );
  }
}
