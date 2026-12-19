import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where [securityReportProvider] asks; replaced in tests.
final securityReportPortProvider = Provider<SecurityReportPort>(
  (ref) => VpnPorts.securityReport,
);

/// What the core measured about the connection: asked for again when the
/// VPN becomes connected and when the connection method changes, and
/// unmeasured while it isn't connected. Only while something shows it.
final securityReportProvider = FutureProvider.autoDispose<SecurityReport>((
  ref,
) async {
  final connected = ref.watch(
    connectionStateProvider.select(
      (s) => s.status == ConnectionStatus.connected,
    ),
  );
  if (!connected) return SecurityReport.unmeasured;
  ref.watch(groupStateProvider.select((g) => g.groupName));
  return ref.watch(securityReportPortProvider).getSecurityReport();
});
