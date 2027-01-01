import 'dart:async';
import 'dart:math' show max;

import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What goes through now: the core is asked every [LiveData.step] while the
/// VPN is connected, the app is on the screen and something shows it. Kept
/// nowhere.
final liveDataProvider =
    NotifierProvider.autoDispose<LiveDataNotifier, LiveData>(
      LiveDataNotifier.new,
    );

class LiveDataNotifier extends AutoDisposeNotifier<LiveData> {
  Timer? _timer;

  /// The sums at the last look, which the next one is measured against.
  DataUse? _last;

  /// Counts the starts, so an answer from before the latest is dropped.
  int _start = 0;

  @override
  LiveData build() {
    final connected = ref.watch(
      connectionStateProvider.select(
        (s) => s.status == ConnectionStatus.connected,
      ),
    );
    if (connected) {
      // What went through while nobody looked isn't one step's.
      final lifecycle = AppLifecycleListener(onHide: _stop, onShow: _begin);
      ref.onDispose(lifecycle.dispose);
      _begin();
    }
    ref.onDispose(_stop);
    return const LiveData();
  }

  void _begin() {
    _stop();
    unawaited(_look());
    _timer = Timer.periodic(LiveData.step, (_) => _look());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _last = null;
    _start++;
  }

  Future<void> _look() async {
    final start = _start;
    final now = await ref.read(dataUsePortProvider).getLiveDataUse();
    if (start != _start || now == null) return;
    final before = _last;
    _last = now;
    if (before == null || before.since != now.since) return;
    state = state.add((
      up: max(0, now.appsUp - before.appsUp),
      down: max(0, now.appsDown - before.appsDown),
    ));
  }
}
