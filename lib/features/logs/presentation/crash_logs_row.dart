import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// The way from the log to the [count] crashes kept on the device.
class CrashLogsRow extends StatelessWidget {
  const CrashLogsRow({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = TextStyle(fontSize: 14.sp, fontFamily: AppTheme.fontFamily);
    return TvFocusRing(
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => CrashLogsDialog.show(context),
          child: SizedBox(
            height: 44.h,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.crashLogs.toUpperCase(),
                    style: text.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Text(
                  NumberFormat.decimalPattern(l10n.localeName).format(count),
                  style: text.copyWith(color: Colors.grey[600]),
                ),
                SizedBox(width: 6.w),
                Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
