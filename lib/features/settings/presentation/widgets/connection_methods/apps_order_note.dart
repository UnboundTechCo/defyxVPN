import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Above the built-in methods or a plan's countries while the app sorts
/// them: by what. It is gone once the user sorts them.
class AppsOrderNote extends StatelessWidget {
  const AppsOrderNote(this.text, {super.key, this.indent = 0});

  final String text;

  /// Extra space before the text, for rows inside a plan.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(12.w + indent, 2.h, 12.w, 6.h),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp,
          fontFamily: AppTheme.fontFamily,
          color: Colors.grey[500],
        ),
      ),
    ),
  );
}
