import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';

/// The protections the Insights screen lists, in its order.
enum SecurityCheck {
  connectedToVpn,
  dnsActive,
  noDnsLeaks,
  locationHidden,
  ipHidden,
}

/// What a check came to. [unknown] when nothing measured it, so it is
/// neither ticked nor called failed.
enum CheckResult { passed, failed, unknown }

/// What the checks are worked out from. Nothing here is guessed: a check
/// passes only on something the app measured.
class SecurityInputs {
  const SecurityInputs({
    required this.status,
    this.exitCountry,
    this.homeCountry,
    this.exitPending = false,
  });

  final ConnectionStatus status;

  /// The country traffic leaves from, as the core reports it.
  final String? exitCountry;

  /// The device's own country, from its time zone; null when unknown.
  final String? homeCountry;

  /// The exit country is being asked for.
  final bool exitPending;

  bool get isConnected => status == ConnectionStatus.connected;

  /// Whether [check] is unknown only because its answer is on the way.
  bool isMeasuring(SecurityCheck check) =>
      check == SecurityCheck.locationHidden &&
      isConnected &&
      exitPending &&
      resultOf(check) == CheckResult.unknown;

  /// The exit country, when the core knows it.
  String? get knownExit {
    final exit = exitCountry?.toLowerCase();
    return exit == null || exit.isEmpty || exit == 'xx' ? null : exit;
  }

  /// Off the VPN nothing protects the device, so every check fails.
  CheckResult resultOf(SecurityCheck check) {
    if (!isConnected) return CheckResult.failed;
    return switch (check) {
      SecurityCheck.connectedToVpn => CheckResult.passed,
      SecurityCheck.locationHidden => _location(),
      // The core's security report will measure these; until then they
      // stay unknown rather than ticked.
      SecurityCheck.dnsActive ||
      SecurityCheck.noDnsLeaks ||
      SecurityCheck.ipHidden => CheckResult.unknown,
    };
  }

  /// Secure while connected and no check failed.
  bool get isSecure =>
      isConnected &&
      SecurityCheck.values.every((c) => resultOf(c) != CheckResult.failed);

  CheckResult _location() {
    final exit = knownExit;
    final home = homeCountry?.toLowerCase();
    if (exit == null || home == null || home.isEmpty) {
      return CheckResult.unknown;
    }
    return exit == home ? CheckResult.failed : CheckResult.passed;
  }
}
