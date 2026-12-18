import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// The protections the Insights screen lists, in its order.
enum SecurityCheck {
  connectedToVpn,
  dnsActive,
  noDnsLeaks,
  locationHidden,
  ipHidden,
}

extension SecurityChecks on ConnectionStatus {
  /// The checks that hold in this state. All of them come with the tunnel:
  /// while it is up, DNS and traffic leave through it.
  Set<SecurityCheck> get passedChecks => this == ConnectionStatus.connected
      ? SecurityCheck.values.toSet()
      : const {};

  bool get isSecure => this == ConnectionStatus.connected;
}
