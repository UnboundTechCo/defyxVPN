import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sends the anonymous once-a-day user count (UsageCount) on connect.
class UsageCountTrigger {
  UsageCountTrigger._();

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    ref.listenManual(conn.connectionStateProvider.select((s) => s.status), (
      _,
      status,
    ) {
      if (status == conn.ConnectionStatus.connected) UsageCount.countToday();
    }, fireImmediately: true);
  }
}
