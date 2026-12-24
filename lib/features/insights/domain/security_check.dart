import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';

/// The protections the Insights screen lists, in its order.
enum SecurityCheck {
  connectedToVpn,
  dnsActive,
  noDnsLeaks,
  locationHidden,
  ipHidden,
}

/// What a check came to. [unknown] when nothing measured it, so it is
/// neither ticked nor called failed. [sameCountry] is the location's alone:
/// the exit is in the device's own country, with the device's address
/// hidden. That isn't ticked either, but it is no fault of the connection.
enum CheckResult { passed, failed, unknown, sameCountry }

/// What the checks are worked out from. Nothing here is guessed: a check
/// passes only on something the app or the core measured.
class SecurityInputs {
  const SecurityInputs({
    required this.status,
    this.report = SecurityReport.unmeasured,
    this.reportPending = false,
    this.exitCountry,
    this.homeCountry,
    this.exitPending = false,
  });

  final ConnectionStatus status;

  /// What the core measured about the connection.
  final SecurityReport report;

  /// The core's report is on its way: asked for, or soon asked for again as
  /// it left checks open.
  final bool reportPending;

  /// The country traffic leaves from, as the core reports it.
  final String? exitCountry;

  /// The device's own country, from its time zone; null when unknown.
  final String? homeCountry;

  /// The exit country is being asked for.
  final bool exitPending;

  bool get isConnected => status == ConnectionStatus.connected;

  /// Whether [check] is unknown only because its answer is on the way.
  bool isMeasuring(SecurityCheck check) {
    if (!isConnected || resultOf(check) != CheckResult.unknown) return false;
    return switch (check) {
      SecurityCheck.connectedToVpn => false,
      SecurityCheck.locationHidden => reportPending || exitPending,
      SecurityCheck.dnsActive ||
      SecurityCheck.noDnsLeaks ||
      SecurityCheck.ipHidden => reportPending,
    };
  }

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
      SecurityCheck.dnsActive => _measured(report.dnsActive),
      SecurityCheck.noDnsLeaks => _measured(report.noDnsLeaks),
      SecurityCheck.ipHidden => _measured(report.ipHidden),
      // At home the country shows whatever the VPN does. Only an address
      // measured as hidden excuses that: until the core has answered, it
      // isn't known, and without that answer the check fails.
      SecurityCheck.locationHidden => switch (_location()) {
        CheckResult.failed when report.ipHidden == true =>
          CheckResult.sameCountry,
        CheckResult.failed when reportPending => CheckResult.unknown,
        final result => result,
      },
    };
  }

  static CheckResult _measured(bool? measured) => switch (measured) {
    true => CheckResult.passed,
    false => CheckResult.failed,
    null => CheckResult.unknown,
  };

  /// Secure while connected and no check failed.
  bool get isSecure =>
      isConnected &&
      SecurityCheck.values.every((c) => resultOf(c) != CheckResult.failed);

  /// Whether traffic leaves from another country. An older core doesn't
  /// report it: then the exit country and the device's time zone tell.
  CheckResult _location() {
    if (report.locationHidden != null) return _measured(report.locationHidden);
    final exit = knownExit;
    final home = homeCountry?.toLowerCase();
    if (exit == null || home == null || home.isEmpty) {
      return CheckResult.unknown;
    }
    return exit == home ? CheckResult.failed : CheckResult.passed;
  }
}
