import 'package:defyx_vpn/features/vpn/data/network_status.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge_ports.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';

/// The VPN feature's ports (vpn/domain/vpn_ports.dart) for other features.
/// They reach the same VpnBridge and NetworkStatus singletons as before.
abstract final class VpnPorts {
  static final _bridge = VpnBridgePorts();

  static VpnStatusPort get status => _bridge;
  static VpnPermissionPort get permission => _bridge;
  static AppWindowPort get window => _bridge;
  static AccountLoginPort get login => _bridge;
  static FlowlineSourcePort get flowline => _bridge;
  static InstalledAppsPort get installedApps => _bridge;
  static SecurityReportPort get securityReport => _bridge;
  static DataUsePort get dataUse => _bridge;
  static ConnectionRatingPort get rating => _bridge;
  static NetworkProbePort get network => NetworkStatus();
}
