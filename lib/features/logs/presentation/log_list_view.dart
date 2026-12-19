import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/presentation/log_line_color.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The shown log lines, coloured by kind, with a clear button over them.
class LogListView extends StatelessWidget {
  const LogListView({
    super.key,
    required this.logs,
    required this.controller,
    required this.onClear,
  });

  final List<String> logs;
  final ScrollController controller;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      child: Stack(
        children: [
          SingleChildScrollView(
            controller: controller,
            child: Padding(
              padding: EdgeInsets.all(12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (logs.isEmpty)
                    Text(
                      'Sample log: [INFO] Connection initialized',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12.sp,
                      ),
                    ),
                  ...logs.map((log) {
                    final textColor = logLineColor(log);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        log,
                        style: TextStyle(
                          color: textColor,
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.sp,
                        ),
                      ),
                    );
                  }),
                  // Add extra space at the bottom for better visibility of last log
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8.h,
            right: 8.w,
            child: TvFocusRing(
              borderRadius: BorderRadius.circular(4.r),
              ringOutset: 2,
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
                      Icon(
                        Icons.clear_all,
                        color: Colors.grey[700],
                        size: 14.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        AppLocalizations.of(context).clear,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
