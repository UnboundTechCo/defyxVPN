import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_log_list.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The crashes of earlier runs kept on this device, to read, copy for
/// support or clear. Opened from Settings › Diagnostics & Experiments.
class CrashLogsDialog extends ConsumerWidget {
  const CrashLogsDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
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
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.secondary,
                    autofocus: TvSupport.isTv,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: AppButton(
                    label: l10n.copyLogs,
                    isDisabled: kept.isEmpty,
                    onPressed: kept.isEmpty
                        ? null
                        : () {
                            final text = crashLogsText(
                              kept,
                              (kind) => crashLogTitle(l10n, kind),
                            );
                            Clipboard.setData(ClipboardData(text: text));
                            ToastUtil.showToast(l10n.crashLogsCopied);
                          },
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
