import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:version/version.dart';

/// One file of a release that the app can download and install itself, as
/// FlowLine's `downloads` field lists it (docs/AUTO_UPDATE.md):
///
/// ```json
/// "downloads": {
///   "github": {
///     "version": "6.7.0",
///     "files": {
///       "android-arm64-v8a": {
///         "urls": ["https://mirror.example/DefyxVPN-Android-arm64-v8a.apk"],
///         "sha256": "<64 hex digits>",
///         "size": 41234567
///       }
///     }
///   }
/// }
/// ```
///
/// FlowLine is signed and DXcore checks it, so [sha256] can be trusted even
/// when a mirror can't.
class UpdateDownload {
  const UpdateDownload({
    required this.version,
    required this.urls,
    required this.sha256,
    required this.size,
  });

  final Version version;

  /// Tried in order until one serves the file.
  final List<Uri> urls;

  /// Lower-case hex SHA-256 of the file.
  final String sha256;

  /// The file's size in bytes.
  final int size;

  static final _hex64 = RegExp(r'^[0-9a-f]{64}$');

  /// The first of [fileKeys] that [downloads] (the `downloads` entry for
  /// this build's store) offers with a valid entry; null when none does.
  static UpdateDownload? pick(Object? downloads, List<String> fileKeys) {
    if (downloads is! Map) return null;
    final version = parseAppVersion(downloads['version']);
    final files = downloads['files'];
    if (version == null || files is! Map) return null;
    for (final key in fileKeys) {
      final download = _parse(version, files[key]);
      if (download != null) return download;
    }
    return null;
  }

  static UpdateDownload? _parse(Version version, Object? entry) {
    if (entry is! Map) return null;
    final sha256 = entry['sha256'];
    final size = entry['size'];
    final rawUrls = entry['urls'];
    if (sha256 is! String || size is! int || size <= 0 || rawUrls is! List) {
      return null;
    }
    final hash = sha256.toLowerCase();
    if (!_hex64.hasMatch(hash)) return null;
    final urls = [
      for (final raw in rawUrls)
        if (raw is String) Uri.tryParse(raw),
    ].whereType<Uri>().where((uri) => uri.isScheme('https')).toList();
    if (urls.isEmpty) return null;
    return UpdateDownload(
      version: version,
      urls: urls,
      sha256: hash,
      size: size,
    );
  }
}
