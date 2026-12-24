import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// Calls the VPN engine: connecting, status and network info through the `com.defyx.vpn` channel.
mixin VpnEngineCalls {
  @protected
  MethodChannel get vpnChannel;

  Future<String?> getVpnStatus() async =>
      await vpnChannel.invokeMethod('getVpnStatus');

  Future<void> setAsnName() async =>
      await vpnChannel.invokeMethod('setAsnName');

  Future<String> getPing() async =>
      (await vpnChannel.invokeMethod('calculatePing')).toString();

  Future<void> setTimezone(String timezone) =>
      vpnChannel.invokeMethod("setTimezone", {"timezone": timezone});

  Future<void> disconnectVpn() async =>
      await vpnChannel.invokeMethod('disconnect');

  Future<void> updateTrayState(String status) async =>
      await vpnChannel.invokeMethod('updateTrayState', {'status': status});

  Future<void> stopVPN() async => await vpnChannel.invokeMethod('stopVPN');

  Future<bool?> connectVpn({String? mode, String? rules, String? apps}) async =>
      await vpnChannel.invokeMethod<bool>('connect', {
        if (mode != null) "mode": mode,
        if (rules != null) "rules": rules,
        if (apps != null) "apps": apps,
      });

  Future<bool?> grantVpnPermission() async =>
      await vpnChannel.invokeMethod<bool>("grantVpnPermission");

  Future<void> startVPN(
    String flowline,
    String pattern,
    bool deepScan,
    bool healthCheck,
  ) async => await vpnChannel.invokeMethod("startVPN", {
    "flowLine": flowline,
    "pattern": pattern,
    "deepScan": deepScan.toString(),
    "healthCheck": healthCheck.toString(),
  });

  /// Windows and Linux: the device moved to another network (see
  /// DesktopNetworkWatch); [link] is its kind of link, or "none".
  Future<void> networkChanged(String link) async {
    try {
      await vpnChannel.invokeMethod('networkChanged', {'link': link});
    } catch (_) {
      // The core learns of it at the next connect.
    }
  }

  Future<bool> isVpnModeEnabled() async {
    try {
      return (await vpnChannel.invokeMethod<bool>("isVpnModeEnabled")) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setConnectionMethod(String method) async =>
      await vpnChannel.invokeMethod("setConnectionMethod", {"method": method});

  Future<String> getFlag() async =>
      (await vpnChannel.invokeMethod<String>('getFlag') ?? "");

  Future<bool> prepareVpn() async =>
      (await vpnChannel.invokeMethod('prepareVPN')) ?? false;

  Future<bool> isVPNPrepared() async =>
      (await vpnChannel.invokeMethod<bool>('isVPNPrepared')) ?? false;

  Future<bool> verifyGateway() async {
    try {
      return (await vpnChannel.invokeMethod<bool>('verifyGateway')) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Windows: start-up is over (the main screen's first run). From
  /// then on the runner reports a window hidden in the tray
  /// as hidden, which stops the app drawing frames for it; start-up needs
  /// them.
  Future<void> startupDone() async {
    try {
      await vpnChannel.invokeMethod('startupDone');
    } catch (_) {}
  }
}
