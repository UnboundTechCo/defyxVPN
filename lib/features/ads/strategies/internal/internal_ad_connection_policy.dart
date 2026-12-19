import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// What a connection change does to the in-house ad.
enum InternalAdAction {
  /// The connection came up: show a fresh ad once routing settles.
  showAfterDelay,

  /// Connected to disconnected: the ad and its countdown go.
  clear,

  none,
}

InternalAdAction internalAdActionFor(
  ConnectionStatus previous,
  ConnectionStatus current,
) {
  if (current == ConnectionStatus.connected &&
      previous != ConnectionStatus.connected) {
    return InternalAdAction.showAfterDelay;
  }
  if (current == ConnectionStatus.disconnected &&
      previous == ConnectionStatus.connected) {
    return InternalAdAction.clear;
  }
  return InternalAdAction.none;
}
