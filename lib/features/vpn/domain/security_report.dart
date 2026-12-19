import 'dart:convert';

/// What the VPN core measured about the connected config, for the Insights
/// checks. A null field was not measured: not connected, the probe failed
/// or timed out, or the core is too old to measure it. The core compares
/// addresses and resolvers itself; only these answers reach the app.
class SecurityReport {
  const SecurityReport({
    this.dnsActive,
    this.noDnsLeaks,
    this.locationHidden,
    this.ipHidden,
  });

  /// Nothing measured.
  static const unmeasured = SecurityReport();

  /// Names resolve through the tunnel's DNS path.
  final bool? dnsActive;

  /// Lookups reach only resolvers outside the device's own network.
  final bool? noDnsLeaks;

  /// Traffic leaves from another country than the device's own.
  final bool? locationHidden;

  /// Sites see another address than the device's own.
  final bool? ipHidden;

  /// Every check the core measures today was answered. The DNS leak test
  /// isn't measured yet, so it isn't waited for.
  bool get isComplete =>
      dnsActive != null && locationHidden != null && ipHidden != null;

  /// The core's answer: its JSON, or the same as a map. Anything else, and
  /// any field that isn't a boolean, reads as not measured.
  factory SecurityReport.parse(Object? raw) {
    Object? json = raw;
    if (raw is String) {
      try {
        json = jsonDecode(raw);
      } on FormatException {
        return unmeasured;
      }
    }
    if (json is! Map) return unmeasured;
    final map = json;
    bool? field(String key) => switch (map[key]) {
      final bool value => value,
      _ => null,
    };
    return SecurityReport(
      dnsActive: field('dnsActive'),
      noDnsLeaks: field('noDnsLeaks'),
      locationHidden: field('locationHidden'),
      ipHidden: field('ipHidden'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SecurityReport &&
      other.dnsActive == dnsActive &&
      other.noDnsLeaks == noDnsLeaks &&
      other.locationHidden == locationHidden &&
      other.ipHidden == ipHidden;

  @override
  int get hashCode =>
      Object.hash(dnsActive, noDnsLeaks, locationHidden, ipHidden);
}
