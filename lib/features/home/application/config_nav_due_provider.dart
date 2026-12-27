import 'dart:async';

import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How long after a connect the config navigator comes up: once our own ad,
/// about 2.5 s in, has had the time to show, so the navigator doesn't rise
/// only to make way for it.
const configNavDelay = Duration(milliseconds: 3500);

/// Whether the connection is old enough for the config navigator. A
/// connection found at start-up counts from when it was made.
final configNavDueProvider = NotifierProvider<ConfigNavDue, bool>(
  ConfigNavDue.new,
);

class ConfigNavDue extends Notifier<bool> {
  @override
  bool build() {
    final (status, connectedAt) = ref.watch(
      connectionStateProvider.select((s) => (s.status, s.connectedAt)),
    );
    if (status != ConnectionStatus.connected) return false;
    if (connectedAt == null) return true;
    final left = configNavDelay - DateTime.now().difference(connectedAt);
    if (left <= Duration.zero) return true;
    // Never longer than the delay, also when the clock was set back.
    final timer = Timer(
      left < configNavDelay ? left : configNavDelay,
      () => state = true,
    );
    ref.onDispose(timer.cancel);
    return false;
  }
}
