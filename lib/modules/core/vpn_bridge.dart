import 'package:defyx_vpn/modules/core/core_login.dart';
import 'package:defyx_vpn/modules/settings/models/installed_app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class VpnBridge {
  VpnBridge._internal();
  static final VpnBridge _instance = VpnBridge._internal();
  factory VpnBridge() => _instance;

  final _methodChannel = MethodChannel('com.defyx.vpn');

  Future<String?> getVpnStatus() async =>
      await _methodChannel.invokeMethod('getVpnStatus');

  /// Android: sends the app to the background (like Home) instead of closing
  /// it.
  Future<void> moveToBackground() async =>
      await _methodChannel.invokeMethod('moveToBackground');

  Future<void> setAsnName() async =>
      await _methodChannel.invokeMethod('setAsnName');

  Future<String> getPing() async =>
      (await _methodChannel.invokeMethod('calculatePing')).toString();

  Future<void> setTimezone(String timezone) =>
      _methodChannel.invokeMethod("setTimezone", {"timezone": timezone});

  Future<void> disconnectVpn() async =>
      await _methodChannel.invokeMethod('disconnect');

  Future<void> stopVPN() async => await _methodChannel.invokeMethod('stopVPN');

  Future<bool> nextStep() async {
    try {
      return (await _methodChannel.invokeMethod<bool>('nextStep')) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool?> connectVpn({String? mode, String? rules, String? apps}) async =>
      await _methodChannel.invokeMethod<bool>('connect', {
        if (mode != null) "mode": mode,
        if (rules != null) "rules": rules,
        if (apps != null) "apps": apps,
      });

  Future<bool?> grantVpnPermission() async =>
      await _methodChannel.invokeMethod<bool>("grantVpnPermission");

  Future<void> startVPN(
    String flowline,
    String pattern,
    bool deepScan,
    bool healthCheck,
  ) async => await _methodChannel.invokeMethod("startVPN", {
    "flowLine": flowline,
    "pattern": pattern,
    "deepScan": deepScan.toString(),
    "healthCheck": healthCheck.toString(),
  });

  Future<bool> isTunnelRunning() async =>
      (await _methodChannel.invokeMethod<bool>("isTunnelRunning")) ?? false;

  Future<bool> startTunnel({
    required String mode,
    required String rules,
    required String apps,
    String dns = '',
  }) async =>
      (await _methodChannel.invokeMethod<bool>("startTunnel", {
        "mode": mode,
        "rules": rules,
        "apps": apps,
        if (dns.isNotEmpty) "dns": dns,
      })) ??
      false;

  /// SHA-256 fingerprints ("AA:BB:...") of the certificates the Android
  /// install is signed with; empty when unknown. See AppIntegrity.
  Future<List<String>> getSigningCertificates() async {
    try {
      return await _methodChannel.invokeListMethod<String>(
            'getSigningCertificates',
          ) ??
          const [];
    } catch (_) {
      return const [];
    }
  }

  /// The Private DNS hostname on Android, or empty when Private DNS is off or
  /// automatic.
  Future<String> getPrivateDnsHost() async {
    try {
      return (await _methodChannel.invokeMethod<String>("getPrivateDnsHost")) ??
          '';
    } catch (_) {
      return '';
    }
  }

  /// Opens the Android network settings, where Private DNS is.
  Future<bool> openNetworkSettings() async {
    try {
      return (await _methodChannel.invokeMethod<bool>("openNetworkSettings")) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// The resolver of the connected step on desktop, which the elevated tunnel
  /// process needs since it runs no steps itself. Empty when there is none.
  Future<String> getTunnelDns() async {
    try {
      return (await _methodChannel.invokeMethod<String>("getTunnelDns")) ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> stopTunnel() async =>
      await _methodChannel.invokeMethod("stopTunnel");

  Future<bool> isVpnModeEnabled() async {
    try {
      return (await _methodChannel.invokeMethod<bool>("isVpnModeEnabled")) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setConnectionMethod(String method) async => await _methodChannel
      .invokeMethod("setConnectionMethod", {"method": method});
  Future<String> getFlowLine(String token) async {
    final isTestMode = dotenv.env['IS_TEST_MODE'] ?? 'false';
    final flowLine = await _methodChannel.invokeMethod<String>('getFlowLine', {
      "isTest": isTestMode,
      "token": token,
    });
    return flowLine ?? '';
  }

  Future<String> getCachedFlowLine() async {
    final info = await _methodChannel.invokeMethod<String>('getCachedFlowLine');
    return info ?? "";
  }

  Future<String> decodeAndVerifyFlowline(String flowLine) async {
    final decoded = await _methodChannel.invokeMethod<String>(
      'decodeAndVerifyFlowline',
      {"flowLine": flowLine},
    );
    return decoded ?? "";
  }

  Future<void> setCacheDir(String cacheDir) async {
    await _methodChannel.invokeMethod('setCacheDir', {"cacheDir": cacheDir});
  }

  /// Wipes and recreates the native VPN engine's on-disk cache. Only implemented on Windows/Linux.
  Future<void> clearVpnCache() async {
    try {
      await _methodChannel.invokeMethod('clearVpnCache');
    } on MissingPluginException {
      // Not implemented on this platform; nothing to clear.
    }
  }

  Future<Uint8List?> getAppIcon(String packageName) async {
    try {
      return await _methodChannel.invokeMethod<Uint8List>('getAppIcon', {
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
      final apps = await _methodChannel.invokeListMethod<Map<dynamic, dynamic>>(
        'getInstalledApps',
      );
      return (apps ?? const []).map(InstalledApp.fromMap).toList();
    } on MissingPluginException {
      return const [];
    }
  }

  Future<String> getSharedDirectory() async =>
      (await _methodChannel.invokeMethod<String>('getSharedDirectory')) ?? "";

  Future<String> getFlag() async =>
      (await _methodChannel.invokeMethod<String>('getFlag') ?? "");

  Future<bool> prepareVpn() async =>
      (await _methodChannel.invokeMethod('prepareVPN')) ?? false;

  Future<bool> isVPNPrepared() async =>
      (await _methodChannel.invokeMethod<bool>('isVPNPrepared')) ?? false;

  /// Windows: start-up is over (the main screen's first run, auto-connect
  /// included). From then on the runner reports a window hidden in the tray
  /// as hidden, which stops the app drawing frames for it; start-up needs
  /// them.
  Future<void> startupDone() async {
    try {
      await _methodChannel.invokeMethod('startupDone');
    } catch (_) {}
  }

  Future<bool> verifyGateway() async {
    try {
      return (await _methodChannel.invokeMethod<bool>('verifyGateway')) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<String> login(String email, String password, String device) async =>
      coreLoginToken(
        await _methodChannel.invokeMethod<String>('login', {
          "email": email,
          "password": password,
          "device": device,
        }),
      );

  Future<String> loginByCode(String code, String device) async =>
      coreLoginToken(
        await _methodChannel.invokeMethod<String>('loginByCode', {
          "code": code,
          "device": device,
        }),
      );
}
