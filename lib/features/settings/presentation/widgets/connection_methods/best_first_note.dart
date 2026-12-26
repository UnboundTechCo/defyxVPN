import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Above the built-in methods or a plan's countries while the app sorts
/// them: what connects best is on top. It is gone once the user sorts them.
class BestFirstNote extends StatelessWidget {
  const BestFirstNote({super.key, this.indent = 0});

  /// Extra space before the text, for rows inside a plan.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(12.w + indent, 2.h, 12.w, 6.h),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        AppLocalizations.of(context).settingsMethodsBestFirst,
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
