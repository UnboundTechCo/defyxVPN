import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/logs/application/copied_logs.dart';
import 'package:defyx_vpn/features/logs/application/crash_logs_provider.dart';
import 'package:defyx_vpn/features/logs/application/log_viewer_notifier.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_log_list.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_row.dart';
import 'package:defyx_vpn/features/logs/presentation/log_dialog_buttons.dart';
import 'package:defyx_vpn/features/logs/presentation/log_list_view.dart';
import 'package:defyx_vpn/features/logs/presentation/log_popup_header.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The log over the page: its newest lines, the way to the crashes kept on
/// the device, if there are any, and a button that copies both for support.
class LogPopupContent extends ConsumerStatefulWidget {
  const LogPopupContent({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: const LogPopupContent(),
    ),
  );

  @override
  ConsumerState<LogPopupContent> createState() => _LogPopupContentState();
}

class _LogPopupContentState extends ConsumerState<LogPopupContent> {
  final ScrollController scrollController = ScrollController();
  late final LogsNotifier _logs = ref.read(logsProvider.notifier);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logs.showLatest();
      _logs.startAutoRefresh();
    });
  }

  @override
  void dispose() {
    // The notifier read in initState: ProviderContainer() here was a new,
    // empty container, so the real timer kept running after the popup.
    _logs.stopAutoRefresh();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final logs = ref.watch(logsProvider).logs;
    final crashes = ref.watch(crashLogsProvider).valueOrNull ?? const [];
    // The crashes open over the log and are shorter than it: it hides
    // meanwhile, and is back once they are closed.
    return Visibility.maintain(
      visible: ModalRoute.isCurrentOf(context) ?? true,
      child: Container(
        padding: EdgeInsets.all(20.w),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LogPopupHeader(isRefreshing: _logs.isRefreshing()),
            if (crashes.isEmpty)
              SizedBox(height: 16.h)
            else ...[
              SizedBox(height: 12.h),
              CrashLogsRow(count: crashes.length),
              SizedBox(height: 8.h),
            ],
            Flexible(
              child: LogListView(
                logs: logs,
                controller: scrollController,
                onClear: _logs.clearLogs,
              ),
            ),
            SizedBox(height: 20.h),
            LogDialogButtons(
              text: () => copiedLogsText(
                // The whole kept log, not only the lines shown.
                log: Log().getLogs(),
                crashes: crashes,
                mostCrashes: crashesCopiedWithLog,
                title: (kind) => crashLogTitle(l10n, kind),
              ),
              copied: l10n.logsCopied,
              canCopy: logs.isNotEmpty || crashes.isNotEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
