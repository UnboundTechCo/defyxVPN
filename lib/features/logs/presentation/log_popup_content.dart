import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/logs/application/log_viewer_notifier.dart';
import 'package:defyx_vpn/features/logs/presentation/log_list_view.dart';
import 'package:defyx_vpn/features/logs/presentation/log_popup_header.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LogPopupContent extends ConsumerStatefulWidget {
  const LogPopupContent({super.key});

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
    final logsState = ref.watch(logsProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients && logsState.logs.isNotEmpty) {
        try {
          // scrollController.animateTo(
          //   scrollController.position.maxScrollExtent,
          //   duration: const Duration(milliseconds: 200),
          //   curve: Curves.easeOut,
          // );
        } catch (e) {
          AppLog.error('Error scrolling to bottom: $e');
        }
      }
    });

    return Container(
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
          LogPopupHeader(
            isRefreshing: ref.read(logsProvider.notifier).isRefreshing(),
          ),
          SizedBox(height: 16.h),
          LogListView(
            logs: logsState.logs,
            controller: scrollController,
            onClear: () => ref.read(logsProvider.notifier).clearLogs(),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppLocalizations.of(context).close,
                  onPressed: () => Navigator.of(context).pop(),
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.secondary,
                  autofocus: TvSupport.isTv,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AppButton(
                  label: AppLocalizations.of(context).copyLogs,
                  onPressed: () {
                    Clipboard.setData(
                      // The whole kept log, not only the lines shown.
                      ClipboardData(text: Log().getLogs()),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context).logsCopied),
                        backgroundColor: const Color(0xFF2A2A2A),
                      ),
                    );
                  },
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
