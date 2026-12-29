import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// What a repackaged copy of the app calls itself, for UsageCount: whether it
/// goes by our name or was renamed, and which package to report to a store.
///
/// Empty for our own builds, whose names we know. A copy can make both up, so
/// nothing is decided by them: AppIntegrity goes by the certificate.
abstract final class CopyName {
  static Map<String, String> of(PackageInfo info) => AppIntegrity.isOfficial
      ? const {}
      : {'app_name': info.appName, 'package_name': info.packageName};
}
