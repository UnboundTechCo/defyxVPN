import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_divider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_selection_actions.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum _AppAction { importSelection, exportSelection }

class SplitTunnelOptionsActions extends ConsumerWidget {
  const SplitTunnelOptionsActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<_AppAction>(
      tooltip: '',
      useRootNavigator: true,
      padding: EdgeInsets.zero,
      menuPadding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      offset: Offset(-14.w, 10.h),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      constraints: BoxConstraints.tightFor(width: 180.w),
      onSelected: (action) => action == _AppAction.importSelection
          ? importSplitTunnelSelection(context, ref)
          : exportSplitTunnelSelection(context, ref),
      itemBuilder: (context) => [
        _menuItem(
          _AppAction.importSelection,
          l10n.splitTunnelImportApps,
          Icons.content_paste,
        ),
        PopupMenuItem<_AppAction>(
          enabled: false,
          height: 1,
          padding: EdgeInsets.zero,
          child: const QuickMenuDivider(),
        ),
        _menuItem(
          _AppAction.exportSelection,
          l10n.splitTunnelExportApps,
          Icons.content_copy,
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.more_vert,
            size: 14.sp,
            weight: 700,
            color: const Color(0xFFD5FFBA),
          ),
          SizedBox(width: 2.w),
          Text(
            l10n.splitTunnelOptions.toUpperCase(),
            style: TextStyle(
              fontSize: 12.sp,
              height: 1,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFD5FFBA),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<_AppAction> _menuItem(
    _AppAction action,
    String title,
    IconData icon,
  ) {
    return PopupMenuItem<_AppAction>(
      value: action,
      height: 44.h,
      padding: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppTheme.fontFamily,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                letterSpacing: 0.3,
              ),
            ),
            Icon(icon, size: 14.sp, color: Colors.black87),
          ],
        ),
      ),
    );
  }
}
