import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';

/// Whether this Android install is one of our builds, by its signing
/// certificate.
///
/// Repackaged copies carry our Firebase settings, so their crashes land in
/// our Crashlytics (seen: com.my.dialog.UpdateDialogHelper, an injected
/// update dialog; a re-signed copy failing GoogleCertificatesRslt). For them
/// TelemetryConsent keeps crash reports and analytics off, and deletes what
/// is stored.
class AppIntegrity {
  AppIntegrity._();

  /// SHA-256 fingerprints of our signing certificates, as "AA:BB:...":
  /// Play's app signing key (Play Console > Test and release > App
  /// integrity > App signing) and the key of the GitHub/website APKs.
  ///
  /// While empty the check is off and every install counts as ours. Leave
  /// none out: an install signed with a missing key loses its reports.
  static const officialSigners = <String>{};

  static bool _official = true;

  /// False only when the install is known to be signed by someone else.
  static bool get isOfficial => _official;

  /// Once at start-up, before TelemetryConsent.load. [signers] looks up the
  /// install's certificates (Android only; main.dart passes VpnBridge's).
  /// Without it there is nothing to check.
  static Future<void> check({
    Set<String> official = officialSigners,
    Future<List<String>> Function()? signers,
  }) async {
    if (official.isEmpty || signers == null) return;
    final found = await signers();
    // Unknown (the lookup failed): counted as ours.
    _official =
        found.isEmpty || found.any((s) => official.contains(s.toUpperCase()));
    if (!_official) AppLog.debug('Signed with an unknown certificate: $found');
  }

  @visibleForTesting
  static void reset() => _official = true;
}
