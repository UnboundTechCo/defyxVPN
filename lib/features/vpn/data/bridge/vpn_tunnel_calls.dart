import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// Calls the system-wide tunnel and its DNS through the `com.defyx.vpn` channel.
mixin VpnTunnelCalls {
  @protected
  MethodChannel get vpnChannel;

  Future<bool> isTunnelRunning() async =>
      (await vpnChannel.invokeMethod<bool>("isTunnelRunning")) ?? false;

  Future<bool> startTunnel({
    required String mode,
    required String rules,
    required String apps,
    String dns = '',
  }) async =>
      (await vpnChannel.invokeMethod<bool>("startTunnel", {
        "mode": mode,
        "rules": rules,
        "apps": apps,
        if (dns.isNotEmpty) "dns": dns,
      })) ??
      false;

  /// Why the last [startTunnel] failed on iOS and macOS: the extension's
  /// answer, or why none came. Null after one that worked, and where the
  /// native side doesn't tell.
  Future<String?> getLastTunnelError() async {
    try {
      return await vpnChannel.invokeMethod<String>("getLastTunnelError");
    } catch (_) {
      return null;
    }
  }

  /// The Private DNS hostname on Android, or empty when Private DNS is off or
  /// automatic.
  Future<String> getPrivateDnsHost() async {
    try {
      return (await vpnChannel.invokeMethod<String>("getPrivateDnsHost")) ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Opens the Android network settings, where Private DNS is.
  Future<bool> openNetworkSettings() async {
    try {
      return (await vpnChannel.invokeMethod<bool>("openNetworkSettings")) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// The resolver of the connected step on desktop, which the elevated tunnel
  /// process needs since it runs no steps itself. Empty when there is none.
  Future<String> getTunnelDns() async {
    try {
      return (await vpnChannel.invokeMethod<String>("getTunnelDns")) ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> stopTunnel() async =>
      await vpnChannel.invokeMethod("stopTunnel");
}
