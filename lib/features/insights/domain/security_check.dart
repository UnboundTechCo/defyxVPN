import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// The protections the Insights screen lists, in its order.
enum SecurityCheck { connectedToVpn, internetThroughVpn, locationHidden }

/// What the checks are worked out from. Nothing here is guessed: each
/// check passes only on something the app measured.
class SecurityInputs {
  const SecurityInputs({
    required this.status,
    this.pingMs = 0,
    this.exitCountry,
    this.homeCountry,
  });

  final ConnectionStatus status;

  /// The ping the core measured through the tunnel; 0 when none yet.
  final int pingMs;

  /// The country traffic leaves from, as the core reports it.
  final String? exitCountry;

  /// The device's own country, from its time zone; null when unknown.
  final String? homeCountry;

  bool get isSecure => status == ConnectionStatus.connected;

  /// The exit country, when the core knows it.
  String? get knownExit {
    final exit = exitCountry?.toLowerCase();
    return exit == null || exit.isEmpty || exit == 'xx' ? null : exit;
  }

  Set<SecurityCheck> get passed {
    if (!isSecure) return const {};
    final exit = knownExit;
    return {
      SecurityCheck.connectedToVpn,
      if (pingMs > 0) SecurityCheck.internetThroughVpn,
      if (exit != null && exit != homeCountry?.toLowerCase())
        SecurityCheck.locationHidden,
    };
  }
}
