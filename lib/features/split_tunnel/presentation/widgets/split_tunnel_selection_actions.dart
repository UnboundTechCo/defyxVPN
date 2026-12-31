import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_clipboard.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_import.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _ClipboardReadFailure implements Exception {
  final Object error;

  const _ClipboardReadFailure(this.error);
}

Future<void> exportSplitTunnelSelection(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final config = await ref.read(splitTunnelProvider.notifier).loadedConfig();
  final text = SplitTunnelSelectionClipboard.exportSelection(
    config.mode,
    config.rules,
    config.apps,
    Platform.operatingSystem,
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

Future<void> importSplitTunnelSelection(
  BuildContext context,
  WidgetRef ref,
) async {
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
        : SplitTunnelSelectionClipboard.parse(text, Platform.operatingSystem);
    if (selection == null) {
      ToastUtil.showToast(l10n.splitTunnelAppsParseFailed);
      return;
    }
    var packages = selection.apps;
    if (Platform.isAndroid && selection.hasAppsSection) {
      final installed = await ref.read(installedAppsProvider.future);
      final installedPackages = installed.map((app) => app.packageName).toSet();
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
