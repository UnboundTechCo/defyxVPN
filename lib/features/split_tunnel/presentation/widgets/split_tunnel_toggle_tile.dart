import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One row of the Apps and Country lists: an icon, a name and the switch
/// that picks it.
class SplitTunnelToggleTile extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool value;
  final VoidCallback onToggle;

  const SplitTunnelToggleTile({
    super.key,
    required this.leading,
    required this.label,
    required this.value,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    // One focus stop per row for the remote: OK toggles the switch. The
    // InkWell and the switch only handle touch. To a screen reader the row
    // is the switch.
    return Semantics(
      toggled: value,
      child: TvFocusable(
        onTap: onToggle,
        handleTaps: false,
        borderRadius: BorderRadius.circular(8.r),
        child: InkWell(
          onTap: onToggle,
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              children: [
                leading,
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontFamily: AppTheme.fontFamily,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: DefyxSwitch(
                    value: value,
                    onChanged: (_) => onToggle(),
                    focusable: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
