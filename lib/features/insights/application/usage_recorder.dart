import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/day_usage.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the Insights history on the device: daily protected time, connect
/// attempts per method and finished speed tests. Nothing leaves the device.
class UsageRecorder {
  UsageRecorder._();

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    if (!ref.read(insightsHistoryEnabledProvider)) return;
    final tracker = ConnectionTracker();
    ref.listenManual(
      groupStateProvider.select((g) => g.groupName),
      (_, name) => tracker.noteMethod(name),
      fireImmediately: true,
    );
    ref.listenManual(connectionStateProvider, (_, state) {
      final change = tracker.onState(state, DateTime.now());
      if (change != null) _save(ref, change);
    }, fireImmediately: true);
    ref.listenManual(speedTestProvider.select((s) => s.testCompleted), (
      was,
      done,
    ) {
      if (was == true || !done) return;
      final result = ref.read(speedTestProvider).result;
      if (result.downloadSpeed <= 0) return;
      final record = SpeedRecord(
        day: DayUsage.keyOf(DateTime.now()),
        download: result.downloadSpeed,
        upload: result.uploadSpeed,
        ping: result.ping,
      );
      _save(ref, (h) => h.addSpeed(record));
    });
  }

  static Future<void> _save(
    WidgetRef ref,
    InsightsHistory Function(InsightsHistory) change,
  ) async {
    try {
      await ref.read(usageHistoryStoreProvider).update(change);
      ref.invalidate(insightsSummaryProvider);
    } catch (e) {
      AppLog.error('Insights history not saved: $e');
    }
  }
}
