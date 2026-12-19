import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the Insights history on the device: daily protected time, split
/// over connection methods and exit countries. Nothing leaves the device.
class UsageRecorder {
  UsageRecorder._();

  /// How often a connection's time so far is saved, so a killed app loses
  /// at most this much.
  static const saveEvery = Duration(minutes: 5);

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    if (!ref.read(insightsHistoryEnabledProvider)) return;
    unawaited(_start(ref));
  }

  static Future<void> _start(WidgetRef ref) async {
    final store = ref.read(usageHistoryStoreProvider);
    final tracker = ConnectionTracker()
      ..resumeAfter = await store.loadCountedUntil().catchError((_) => null);
    // One save at a time, in order, so none overwrites another.
    var saving = Future<void>.value();
    void apply(HistoryChange? change) {
      if (change == null) return;
      final until = tracker.countedUntil;
      saving = saving.then((_) => _save(ref, change, until));
    }

    void checkpoint() => apply(tracker.checkpoint(DateTime.now()));
    AppLifecycleListener(onHide: checkpoint, onPause: checkpoint);
    Timer? timer;
    ref.listenManual(
      groupStateProvider.select((g) => g.groupName),
      (_, name) => apply(tracker.noteMethod(name, DateTime.now())),
      fireImmediately: true,
    );
    var watchingExit = false;
    ref.listenManual(connectionStateProvider, (_, state) {
      apply(tracker.onState(state, DateTime.now()));
      if (state.status != ConnectionStatus.connected) {
        timer?.cancel();
        timer = null;
        return;
      }
      timer ??= Timer.periodic(saveEvery, (_) => checkpoint());
      if (watchingExit) return;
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

  static Future<void> _save(
    WidgetRef ref,
    HistoryChange change,
    DateTime? countedUntil,
  ) async {
    try {
      final store = ref.read(usageHistoryStoreProvider);
      await store.update(change);
      await store.saveCountedUntil(countedUntil);
      ref.invalidate(insightsSummaryProvider);
    } catch (e) {
      AppLog.error('Insights history not saved: $e');
    }
  }
}
