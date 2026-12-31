import 'dart:io';

import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_divider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_clipboard.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_import.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum _AppAction { importSelection, exportSelection }

class _ClipboardReadFailure implements Exception {
  final Object error;

  const _ClipboardReadFailure(this.error);
}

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
          ? _import(context, ref)
          : _export(context, ref),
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

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final config = await ref.read(splitTunnelProvider.notifier).loadedConfig();
    final text = SplitTunnelSelectionClipboard.exportSelection(
      config.mode,
      config.rules,
      config.apps,
      _os,
    );
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on PlatformException catch (e) {
      _clipboardFailed(l10n, e);
      return;
    } on MissingPluginException catch (e) {
      _clipboardFailed(l10n, e);
      return;
    }
    ToastUtil.showToast(l10n.splitTunnelAppsCopied);
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final data = await _readClipboard();
      final text = data?.text?.trim();
      if (text == null || text.isEmpty) {
        ToastUtil.showToast(l10n.splitTunnelAppsClipboardEmpty);
        return;
      }
      final isLegacy = Platform.isAndroid && !text.trimLeft().startsWith('#');
      final selection = isLegacy
          ? SplitTunnelSelectionClipboard.parseLegacy(text)
          : SplitTunnelSelectionClipboard.parse(text, _os);
      if (selection == null) {
        ToastUtil.showToast(l10n.splitTunnelAppsParseFailed);
        return;
      }
      var packages = selection.apps;
      if (Platform.isAndroid && selection.hasAppsSection) {
        final installed = await ref.read(installedAppsProvider.future);
        final installedPackages = installed
            .map((app) => app.packageName)
            .toSet();
        packages = packages.where(installedPackages.contains).toList();
      }
      await ref
          .read(splitTunnelProvider.notifier)
          .importSelection(
            SplitTunnelSelectionImport(
              domain: selection.domain,
              geoip: selection.geoip,
              apps: packages,
              mode: selection.mode,
              hasDomainSection: selection.hasDomainSection,
              hasGeoipSection: selection.hasGeoipSection,
              hasAppsSection: selection.hasAppsSection,
            ),
          );
      ToastUtil.showToast(l10n.splitTunnelAppsImported);
    } on _ClipboardReadFailure catch (e) {
      _clipboardFailed(l10n, e.error);
    } catch (e) {
      _importFailed(l10n, e);
    }
  }

  Future<ClipboardData?> _readClipboard() async {
    try {
      return await Clipboard.getData(Clipboard.kTextPlain);
    } catch (e) {
      throw _ClipboardReadFailure(e);
    }
  }

  void _clipboardFailed(AppLocalizations l10n, Object error) {
    AppLog.error('Clipboard operation failed: $error');
    ToastUtil.showToast(l10n.splitTunnelAppsClipboardFailed);
  }

  void _importFailed(AppLocalizations l10n, Object error) {
    AppLog.error('Split tunnel selection import failed: $error');
    ToastUtil.showToast(l10n.splitTunnelAppsParseFailed);
  }

  static String get _os => Platform.operatingSystem;
}
