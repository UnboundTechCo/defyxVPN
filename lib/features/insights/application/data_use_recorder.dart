import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/application/usage_recorder.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps in the Insights history how much data went through Defyx, as the
/// VPN core counts it. Nothing leaves the device.
class DataUseRecorder {
  DataUseRecorder._();

  /// Once, from the app's initState. It counts at once, for what went
  /// through while the app was closed.
  static void attach(WidgetRef ref) {
    if (!ref.read(insightsHistoryEnabledProvider)) return;
    // One count at a time: an older answer must not follow a newer one.
    var counting = Future<void>.value();
    void count() => counting = counting.then((_) => _count(ref));
    // An iPhone stops the app while it isn't open, and the VPN goes on.
    AppLifecycleListener(onShow: count, onHide: count, onPause: count);
    Timer? timer;
    ref.listenManual(connectionStateProvider.select((s) => s.status), (
      _,
      status,
    ) {
      if (status == ConnectionStatus.connected) {
        timer ??= Timer.periodic(UsageRecorder.saveEvery, (_) => count());
        return;
      }
      timer?.cancel();
      timer = null;
      count();
    });
    count();
  }

  static Future<void> _count(WidgetRef ref) async {
    try {
      final runs = await ref.read(dataUsePortProvider).getDataUse();
      if (runs.isEmpty) return;
      await ref.read(usageHistoryStoreProvider).countData(runs);
      ref.invalidate(insightsSummaryProvider);
    } catch (e) {
      AppLog.error('Data use not counted: $e');
    }
  }
}
