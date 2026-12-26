import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';

/// Whether this Android install is one of our builds, by its signing
/// certificate.
///
/// Repackaged copies carry our Firebase settings, so their crashes land in
/// our Crashlytics (seen: com.my.dialog.UpdateDialogHelper, an injected
/// update dialog; a re-signed copy failing GoogleCertificatesRslt). For them
/// TelemetryConsent keeps crash reports and analytics off, and deletes what
/// is stored, and CopyBlock keeps them from connecting.
class AppIntegrity {
  AppIntegrity._();

  /// SHA-256 fingerprints of our signing certificates, as "AA:BB:...":
  /// Play's app signing key (Play Console > Test and release > App
  /// integrity > App signing) and the key of the GitHub/website APKs.
  ///
  /// While empty the check is off and every install counts as ours. Leave
  /// none out: an install signed with a missing key can't connect.
  static const officialSigners = <String>{};

  static final _sha256 = RegExp(r'^[0-9A-F]{64}$');

  static bool _official = true;
  static String? _signer;

  /// False only when the install is known to be signed by someone else.
  static bool get isOfficial => _official;

  /// SHA-256 of the certificate this Android install is signed with now, as
  /// 64 upper-case hex digits; null when unknown. UsageCount sends it, so
  /// copies show up even while [officialSigners] is empty.
  static String? get signer => _signer;

  /// Once at start-up, before TelemetryConsent.load. [signers] looks up the
  /// install's certificates (Android only; main.dart passes VpnBridge's).
  /// Without it there is nothing to check.
  static Future<void> check({
    Set<String> official = officialSigners,
    Future<List<String>> Function()? signers,
  }) async {
    if (signers == null) return;
    final found = [for (final s in await signers()) s.toUpperCase()];
    _signer = _currentOf(found);
    // Unknown (the lookup failed): counted as ours.
    _official =
        official.isEmpty || found.isEmpty || found.any(official.contains);
    if (!_official) AppLog.debug('Signed with an unknown certificate: $found');
  }

  /// Android lists the certificates oldest first. Anything but a SHA-256 is
  /// left out: the server would refuse the whole count.
  static String? _currentOf(List<String> fingerprints) {
    if (fingerprints.isEmpty) return null;
    final hex = fingerprints.last.replaceAll(':', '');
    return _sha256.hasMatch(hex) ? hex : null;
  }

  @visibleForTesting
  static void reset() {
    _official = true;
    _signer = null;
  }
}
