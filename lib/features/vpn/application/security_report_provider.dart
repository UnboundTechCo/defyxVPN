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

/// How many answers may leave a check open before the app stops saying that
/// it is still checking: about 90 seconds on a slow network. Some checks
/// can't be answered in a session at all.
const int securityReportTries = 3;

/// What a report is about: whether the VPN is connected, and how.
final _connectionProvider = Provider.autoDispose<(bool, String)>(
  (ref) => (
    ref.watch(
      connectionStateProvider.select(
        (s) => s.status == ConnectionStatus.connected,
      ),
    ),
    ref.watch(groupStateProvider.select((g) => g.groupName)),
  ),
);

/// How often the core has answered about this connection.
class _Answers extends AutoDisposeNotifier<int> {
  @override
  int build() {
    ref.watch(_connectionProvider);
    return 0;
  }

  void add() => state++;
}

final _answersProvider = NotifierProvider.autoDispose<_Answers, int>(
  _Answers.new,
);

/// What the core measured about the connection: asked for again when the
/// VPN becomes connected, when the connection method changes and, while a
/// check is still unanswered, every [securityReportRetryProvider]. A probe
/// can fail in the first seconds of a connection. Unmeasured while it isn't
/// connected. Only while something shows it.
final securityReportProvider = FutureProvider.autoDispose<SecurityReport>((
  ref,
) async {
  final (connected, _) = ref.watch(_connectionProvider);
  if (!connected) return SecurityReport.unmeasured;
  final answers = ref.watch(_answersProvider.notifier);
  final port = ref.watch(securityReportPortProvider);
  final retryAfter = ref.watch(securityReportRetryProvider);
  var disposed = false;
  Timer? retry;
  ref.onDispose(() {
    disposed = true;
    retry?.cancel();
  });
  final report = await port.getSecurityReport();
  if (disposed) return report;
  answers.add();
  if (!report.isComplete) retry = Timer(retryAfter, ref.invalidateSelf);
  return report;
});

/// Whether the checks still open are being worked on: the core is asked for
/// the first time, or will be asked again within [securityReportTries].
/// After those it is still asked again, without saying so.
final securityReportPendingProvider = Provider.autoDispose<bool>((ref) {
  final report = ref.watch(securityReportProvider);
  if (report.isLoading && !report.isRefreshing) return true;
  final complete = report.valueOrNull?.isComplete ?? false;
  return !complete && ref.watch(_answersProvider) < securityReportTries;
});
