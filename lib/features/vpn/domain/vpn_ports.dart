import 'dart:typed_data';

import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/installed_app.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';

// Narrow views of the platform bridge (VpnBridge) and the network checks
// (NetworkStatus) for other features: each sees only what it calls. Get
// them from VpnPorts (vpn/application).

/// The tunnel's state as the platform reports it ("connected", ...).
abstract interface class VpnStatusPort {
  Future<String?> getVpnStatus();
}

/// The system's VPN permission and the gateway check before connecting.
abstract interface class VpnPermissionPort {
  Future<bool> prepareVpn();
  Future<bool> verifyGateway();
}

/// The desktop window around the app (the Windows runner).
abstract interface class AppWindowPort {
  /// Start-up is over: from now on a window hidden in the tray stops drawing.
  Future<void> startupDone();
}

/// Signing in through the VPN core. Each returns the account's tokens;
/// [device] is this device as JSON (id, OS, name, token mode). A refusal
/// throws.
abstract interface class AccountLoginPort {
  Future<SignInTokens> login(String email, String password, String device);
  Future<SignInTokens> loginByCode(String code, String device);
}

/// The flowline as the VPN core fetches, caches and verifies it.
abstract interface class FlowlineSourcePort {
  Future<String> getFlowLine(String token);
  Future<String> getCachedFlowLine();
  Future<String> decodeAndVerifyFlowline(String flowLine);
}

/// The installed apps that split tunnelling can include or leave out.
abstract interface class InstalledAppsPort {
  Future<List<InstalledApp>> getInstalledApps();
  Future<Uint8List?> getAppIcon(String packageName);
}

/// Whether there is a network, and the flag of the country traffic leaves
/// from.
abstract interface class NetworkProbePort {
  Future<bool> checkConnectivity();
  Future<String> getFlag();
}

/// What the VPN core measured about the connection.
abstract interface class SecurityReportPort {
  Future<SecurityReport> getSecurityReport();
}

/// How much the connections carried, as the VPN core counts it.
abstract interface class DataUsePort {
  /// The core's runs this device still knows of, the running one last;
  /// empty where nothing counts.
  Future<List<DataUse>> getDataUse();

  /// The running one as it stands now, to ask for every few seconds; null
  /// where nothing counts.
  Future<DataUse?> getLiveDataUse();
}

/// The core's memory of which connections work well.
abstract interface class ConnectionRatingPort {
  /// Whether the core took it.
  Future<bool> rateConnection({required bool good});
}
