import 'dart:typed_data';

import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/installed_app.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';

/// The ports other features use, each passed straight to [VpnBridge].
class VpnBridgePorts
    implements
        VpnStatusPort,
        VpnPermissionPort,
        AppWindowPort,
        AccountLoginPort,
        FlowlineSourcePort,
        InstalledAppsPort,
        SecurityReportPort,
        DataUsePort,
        ConnectionRatingPort {
  VpnBridgePorts([VpnBridge? bridge]) : _bridge = bridge ?? VpnBridge();

  final VpnBridge _bridge;

  @override
  Future<String?> getVpnStatus() => _bridge.getVpnStatus();

  @override
  Future<bool> prepareVpn() => _bridge.prepareVpn();

  @override
  Future<bool> verifyGateway() => _bridge.verifyGateway();

  @override
  Future<void> startupDone() => _bridge.startupDone();

  @override
  Future<SignInTokens> login(String email, String password, String device) =>
      _bridge.login(email, password, device);

  @override
  Future<SignInTokens> loginByCode(String code, String device) =>
      _bridge.loginByCode(code, device);

  @override
  Future<String> getFlowLine(String token) => _bridge.getFlowLine(token);

  @override
  Future<String> getCachedFlowLine() => _bridge.getCachedFlowLine();

  @override
  Future<String> decodeAndVerifyFlowline(String flowLine) =>
      _bridge.decodeAndVerifyFlowline(flowLine);

  @override
  Future<List<InstalledApp>> getInstalledApps() => _bridge.getInstalledApps();

  @override
  Future<Uint8List?> getAppIcon(String packageName) =>
      _bridge.getAppIcon(packageName);

  @override
  Future<SecurityReport> getSecurityReport() => _bridge.getSecurityReport();

  @override
  Future<List<DataUse>> getDataUse() => _bridge.getDataUse();

  @override
  Future<DataUse?> getLiveDataUse() => _bridge.getLiveDataUse();

  @override
  Future<bool> rateConnection({required bool good}) =>
      _bridge.rateConnection(good: good);
}
