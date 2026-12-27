import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/home/application/config_nav_due_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_position_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the next config is worth a try: the core found the connection slow,
/// that the apps get no answers through it, or that it carries nothing any
/// more.
enum NextConfigReason { slow, failing, dead }

/// Which config or group is in use, out of how many, counting from 1.
typedef ConfigNavCount = ({int at, int of});

/// What the config navigator over the nav bar offers.
class ConfigNav {
  const ConfigNav({
    this.visible = false,
    this.waiting = false,
    this.canGoBack = false,
    this.offerNext,
    this.config,
    this.group,
  });

  /// Connected, with somewhere to move to: another group (step), or another
  /// config in the connected one.
  final bool visible;

  /// Just connected: the navigator holds back until an ad has had the time
  /// to show ([configNavDelay]).
  final bool waiting;

  /// There is somewhere to go back to: where it was connected before a move
  /// of this connection. Never right after a connect, nor at the first config
  /// of the first group; PRV is hidden then.
  final bool canGoBack;

  /// Why to offer the next config, or null for no offer. Without another
  /// config (not [visible]) the same move connects again.
  final NextConfigReason? offerNext;

  /// Which config of the group is in use; null when the core didn't say.
  final ConfigNavCount? config;

  /// Which group is in use; null when the core didn't say.
  final ConfigNavCount? group;

  @override
  bool operator ==(Object other) =>
      other is ConfigNav &&
      other.visible == visible &&
      other.waiting == waiting &&
      other.canGoBack == canGoBack &&
      other.offerNext == offerNext &&
      other.config == config &&
      other.group == group;

  @override
  int get hashCode =>
      Object.hash(visible, waiting, canGoBack, offerNext, config, group);
}

final configNavProvider = Provider<ConfigNav>((ref) {
  final connected = ref.watch(
    connectionStateProvider.select(
      (state) => state.status == ConnectionStatus.connected,
    ),
  );
  final flowLine = ref.watch(flowLineProvider);
  final position = ref.watch(configPositionProvider);
  final atTheStart = flowLine.step <= 1 && position.item == 1;
  // An unknown count (0) still offers the next group, as before.
  final visible = connected && (flowLine.totalSteps != 1 || position.items > 1);
  final reason = switch (ref.watch(coreConnectionQualityProvider)) {
    CoreConnectionQuality.slow => NextConfigReason.slow,
    CoreConnectionQuality.failing => NextConfigReason.failing,
    CoreConnectionQuality.dead => NextConfigReason.dead,
    CoreConnectionQuality.ok || CoreConnectionQuality.unknown => null,
  };
  return ConfigNav(
    visible: visible,
    waiting: connected && !ref.watch(configNavDueProvider),
    offerNext: connected ? reason : null,
    canGoBack: !atTheStart && position.back > 0,
    config: _count(position.item, position.items),
    group: _count(flowLine.step, flowLine.totalSteps),
  );
});

ConfigNavCount? _count(int at, int of) =>
    at < 1 || of < at ? null : (at: at, of: of);
