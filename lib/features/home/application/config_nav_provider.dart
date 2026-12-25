import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_position_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why the next config is worth a try: the core found the connection slow,
/// or that it carries nothing any more.
enum NextConfigReason { slow, dead }

/// What the config navigator over the nav bar offers.
class ConfigNav {
  const ConfigNav({
    this.visible = false,
    this.canGoBack = false,
    this.offerNext,
  });

  /// Connected, with somewhere to move to: another group (step), or another
  /// config in the connected one.
  final bool visible;

  /// There is somewhere to go back to: where it was connected before a
  /// move, or else a config or group before this one. Never at the first
  /// config of the first group, where PRV is greyed out.
  final bool canGoBack;

  /// Why to offer the next config, or null for no offer; only while
  /// [visible].
  final NextConfigReason? offerNext;

  @override
  bool operator ==(Object other) =>
      other is ConfigNav &&
      other.visible == visible &&
      other.canGoBack == canGoBack &&
      other.offerNext == offerNext;

  @override
  int get hashCode => Object.hash(visible, canGoBack, offerNext);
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
    CoreConnectionQuality.dead => NextConfigReason.dead,
    CoreConnectionQuality.ok || CoreConnectionQuality.unknown => null,
  };
  return ConfigNav(
    visible: visible,
    offerNext: visible ? reason : null,
    canGoBack:
        !atTheStart &&
        (position.back > 0 || flowLine.step > 1 || position.item > 1),
  );
});
