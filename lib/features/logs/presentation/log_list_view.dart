import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/presentation/log_clear_button.dart';
import 'package:defyx_vpn/features/logs/presentation/log_line_color.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The shown log lines, coloured by kind, with a clear button over them, or a
/// note that there are none. The lines are the core's and the app's own words
/// and read left to right in every language.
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
    final box = BoxDecoration(
      color: const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(12.r),
    );
    if (logs.isEmpty) {
      return Container(
        decoration: box,
        padding: EdgeInsets.all(16.w),
        child: Text(
          AppLocalizations.of(context).appLogsEmpty,
          style: TextStyle(
            color: Colors.black54,
            fontFamily: AppTheme.fontFamily,
            fontSize: 12.sp,
          ),
        ),
      );
    }

    return Container(
      decoration: box,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6,
      ),
      child: Stack(
        // Lines shorter than the box start on its left, too.
        alignment: Alignment.topLeft,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              controller: controller,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final log in logs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          log,
                          style: TextStyle(
                            color: logLineColor(log),
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    // Add extra space at the bottom for better visibility of last log
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 8.h,
            right: 8.w,
            child: LogClearButton(onClear: onClear),
          ),
        ],
      ),
    );
  }
}
