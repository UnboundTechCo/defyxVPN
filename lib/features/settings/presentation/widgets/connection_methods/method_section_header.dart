import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_chevron.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The header of a connection-method section (Premium, Market, Built-in,
/// Rewards). Tapping it, or OK on the remote, opens or closes the section.
class MethodSectionHeader extends StatelessWidget {
  const MethodSectionHeader({
    super.key,
    required this.title,
    required this.summary,
    required this.expanded,
    required this.onTap,
    this.showDivider = false,
    this.focusNode,
    this.onFocusChange,
  });

  final String title;

  /// What the section holds, e.g. "2 of 5 on".
  final String summary;
  final bool expanded;
  final VoidCallback onTap;

  /// A line above the header, between it and the section before.
  final bool showDivider;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13.sp,
      fontFamily: AppTheme.fontFamily,
      fontWeight: FontWeight.w400,
      color: Colors.grey[400],
      letterSpacing: 0.5,
    );

    return Column(
      children: [
        if (showDivider)
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
        TvFocusable(
          focusNode: focusNode,
          onTap: onTap,
          onFocusChange: onFocusChange,
          borderRadius: BorderRadius.circular(8.r),
          child: Semantics(
            button: true,
            expanded: expanded,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  Text(summary, style: style.copyWith(color: Colors.grey[500])),
                  SizedBox(width: 8.w),
                  MethodChevron(expanded: expanded),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
