import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/logs/application/log_viewer_notifier.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The log viewer's title, auto-refresh light and refresh button.
class LogPopupHeader extends ConsumerWidget {
  const LogPopupHeader({super.key, required this.isRefreshing});

  /// Whether the log refreshes itself; shown as a green or red light.
  final bool isRefreshing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            AppLocalizations.of(context).appLogs,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.black,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              fontFamily: AppTheme.fontFamily,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          flex: 3,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isRefreshing ? Colors.green : Colors.red,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).autoRefresh,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              IconButton(
                tooltip: AppLocalizations.of(context).spokenRefresh,
                icon: Icon(Icons.refresh, color: Colors.grey[700]),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => ref.read(logsProvider.notifier).fetchLogs(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
