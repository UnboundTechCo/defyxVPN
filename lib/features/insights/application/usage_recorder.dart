import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/application/usage_session_tracker.dart';
import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Records each connection on the device for the Insights screen: how long
/// it lasted, its method's group and its exit country. Nothing leaves the
/// device.
class UsageRecorder {
  UsageRecorder._();

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    final tracker = UsageSessionTracker();
    ref.listenManual(
      groupStateProvider.select((g) => g.groupName),
      (_, name) => tracker.noteProtocol(name),
      fireImmediately: true,
    );
    // The home screen loads the flag while connected; don't fetch it here.
    ref.listenManual(connectionStateProvider, (_, state) {
      if (tracker.isTracking && ref.exists(flagProvider)) {
        tracker.noteLocation(ref.read(flagProvider).valueOrNull);
      }
      final ended = tracker.onState(state, DateTime.now());
      if (ended != null) _save(ref, ended);
    }, fireImmediately: true);
  }

  static Future<void> _save(WidgetRef ref, UsageSession session) async {
    try {
      await ref.read(usageHistoryStoreProvider).add(session);
      ref.invalidate(insightsSummaryProvider);
    } catch (e) {
      AppLog.error('Insights session not saved: $e');
    }
  }
}
