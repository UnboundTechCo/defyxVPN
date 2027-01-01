import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/application/copied_logs.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_log_list.dart';
import 'package:defyx_vpn/features/logs/presentation/log_dialog_buttons.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The crashes of earlier runs kept on this device, to read, copy for
/// support or clear. Opened from the log.
class CrashLogsDialog extends ConsumerWidget {
  const CrashLogsDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    // The log under it has darkened the page already.
    barrierColor: Colors.transparent,
    builder: (context) => const CrashLogsDialog(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final crashes = ref.watch(crashLogsProvider);
    final kept = crashes.valueOrNull ?? const [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.crashLogs,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 20.sp,
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.crashLogsNote,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 16.h),
            if (crashes.isLoading)
              const Center(child: CircularProgressIndicator())
            else
              CrashLogList(
                crashes: kept,
                onClear: () => ref.read(crashLogsProvider.notifier).clear(),
              ),
            SizedBox(height: 20.h),
            LogDialogButtons(
              text: () => copiedLogsText(
                crashes: kept,
                title: (kind) => crashLogTitle(l10n, kind),
              ),
              copied: l10n.crashLogsCopied,
              canCopy: kept.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
