import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The small Clear button over a log.
class LogClearButton extends StatelessWidget {
  const LogClearButton({super.key, required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TvFocusRing(
      borderRadius: BorderRadius.circular(4.r),
      ringOutset: 2,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onClear,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.clear_all, color: Colors.grey[700], size: 14.sp),
                SizedBox(width: 4.w),
                Text(
                  AppLocalizations.of(context).clear,
                  style: TextStyle(color: Colors.grey[700], fontSize: 10.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
