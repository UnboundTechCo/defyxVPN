import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// With Private DNS set to a hostname, Android sends all DNS to that server
/// through the VPN, and servers that only answer their own country or
/// customers then fail, so no site opens. The user is told once per
/// hostname, since many such servers work fine.
class PrivateDnsNotice {
  PrivateDnsNotice(this._vpnBridge, this._ui);

  static const _privateDnsNoticeKey = 'private_dns_notice_host';

  final VpnBridge _vpnBridge;
  final VpnUiPort _ui;

  /// After a connect. Never throws.
  Future<void> show() async {
    if (!Platform.isAndroid) return;
    try {
      final host = await _vpnBridge.getPrivateDnsHost();
      if (host.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_privateDnsNoticeKey) == host) return;

      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await prefs.setString(_privateDnsNoticeKey, host);
      if (!context.mounted) return;

      final openSettings = await _ui.showPrivateDnsDialog(context, host);
      if (openSettings == true) {
        await _vpnBridge.openNetworkSettings();
      }
    } catch (e) {
      AppLog.error('Private DNS notice failed: $e');
    }
  }
}
