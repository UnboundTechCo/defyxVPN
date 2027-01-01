import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Says that some methods come from an imported file, and removes them.
class ImportedConfigsNotice extends ConsumerWidget {
  const ImportedConfigsNotice({super.key});

  void _askToRemove(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Read now: the toast can outlive this widget.
    final flowline = ref.read(flowlineServiceProvider);
    ToastUtil.confirm(
      l10n,
      l10n.importedConfigsRemoveQuestion,
      onConfirm: () async {
        await flowline.removeImported();
        // The core's own copy can still be the imported file.
        await flowline.saveFlowline(offlineMode: false, forceUpdate: true);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.all(16.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16.h,
        children: [
          Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEA9F),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Center(
              child: AppIcons.vpnCloud(width: 24.w, height: 24.h),
            ),
          ),
          Expanded(
            child: Text(
              l10n.importedConfigsNotice,
              style: TextStyle(fontSize: 14.sp, color: Colors.black87),
            ),
          ),
          TextButton(
            onPressed: () => _askToRemove(context, ref),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFF2F2F2),
              padding: EdgeInsets.all(10.h),
            ),
            child: Text(l10n.importedConfigsRemove),
          ),
        ],
      ),
    );
  }
}
