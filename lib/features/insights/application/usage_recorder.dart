import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the Insights history on the device: daily protected time, split
/// over connection methods and exit countries. Nothing leaves the device.
class UsageRecorder {
  UsageRecorder._();

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    if (!ref.read(insightsHistoryEnabledProvider)) return;
    final tracker = ConnectionTracker();
    void apply(HistoryChange? change) {
      if (change != null) _save(ref, change);
    }

    ref.listenManual(
      groupStateProvider.select((g) => g.groupName),
      (_, name) => apply(tracker.noteMethod(name, DateTime.now())),
      fireImmediately: true,
    );
    var watchingExit = false;
    ref.listenManual(connectionStateProvider, (_, state) {
      apply(tracker.onState(state, DateTime.now()));
      if (watchingExit || state.status != ConnectionStatus.connected) return;
      // The exit country is asked for only once connected, as the home
      // screen does; refreshes go through loading, so each connection
      // reports its own.
      watchingExit = true;
      ref.listenManual(flagProvider, (_, flag) {
        if (flag case AsyncData(:final value)) {
          apply(tracker.noteExit(value, DateTime.now()));
        }
      }, fireImmediately: true);
    }, fireImmediately: true);
  }

  static Future<void> _save(WidgetRef ref, HistoryChange change) async {
    try {
      await ref.read(usageHistoryStoreProvider).update(change);
      ref.invalidate(insightsSummaryProvider);
    } catch (e) {
      AppLog.error('Insights history not saved: $e');
    }
  }
}
