import 'dart:async';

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

/// How long an incomplete report stands before the core is asked again: as
/// long as the core waits before it measures again.
final securityReportRetryProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 30),
);

/// What the core measured about the connection: asked for again when the
/// VPN becomes connected, when the connection method changes and, while a
/// check is still unanswered, every [securityReportRetryProvider]. A probe
/// can fail in the first seconds of a connection. Unmeasured while it isn't
/// connected. Only while something shows it.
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
  final port = ref.watch(securityReportPortProvider);
  final retryAfter = ref.watch(securityReportRetryProvider);
  var disposed = false;
  Timer? retry;
  ref.onDispose(() {
    disposed = true;
    retry?.cancel();
  });
  final report = await port.getSecurityReport();
  if (!disposed && !report.isComplete) {
    retry = Timer(retryAfter, ref.invalidateSelf);
  }
  return report;
});
