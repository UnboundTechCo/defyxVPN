import 'package:defyx_vpn/features/split_tunnel/domain/installed_app.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// Calls the device: app, cache and installed apps through the `com.defyx.vpn` channel.
mixin VpnDeviceCalls {
  @protected
  MethodChannel get vpnChannel;

  /// Android: sends the app to the background (like Home) instead of closing
  /// it.
  Future<void> moveToBackground() async =>
      await vpnChannel.invokeMethod('moveToBackground');

  /// SHA-256 fingerprints ("AA:BB:...") of the certificates the Android
  /// install is signed with; empty when unknown. See AppIntegrity.
  Future<List<String>> getSigningCertificates() async {
    try {
      return await vpnChannel.invokeListMethod<String>(
            'getSigningCertificates',
          ) ??
          const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> setCacheDir(String cacheDir) async {
    await vpnChannel.invokeMethod('setCacheDir', {"cacheDir": cacheDir});
  }

  /// Wipes and recreates the native VPN engine's on-disk cache. Only implemented on Windows/Linux.
  Future<void> clearVpnCache() async {
    try {
      await vpnChannel.invokeMethod('clearVpnCache');
    } on MissingPluginException {
      // Not implemented on this platform; nothing to clear.
    }
  }

  Future<Uint8List?> getAppIcon(String packageName) async {
    try {
      return await vpnChannel.invokeMethod<Uint8List>('getAppIcon', {
        'packageName': packageName,
      });
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<List<InstalledApp>> getInstalledApps() async {
    try {
      final apps = await vpnChannel.invokeListMethod<Map<dynamic, dynamic>>(
        'getInstalledApps',
      );
      return (apps ?? const []).map(InstalledApp.fromMap).toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<String> getSharedDirectory() async =>
      (await vpnChannel.invokeMethod<String>('getSharedDirectory')) ?? "";
}
