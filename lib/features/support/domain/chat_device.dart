/// The device a chat message is sent from, so the support assistant doesn't
/// ask which platform the user is on. Only the platform and two versions:
/// never a model, name or id.
class ChatDevice {
  ChatDevice({String? platform, String? osVersion, String? appVersion})
    : platform = _platforms.contains(platform) ? platform : null,
      osVersion = _version(osVersion),
      appVersion = _version(appVersion);

  /// android (Android TV too), ios, macos, windows or linux.
  final String? platform;

  /// "14", "18.2", "13.6.1", "10.0.26100", "24.04".
  final String? osVersion;

  /// "5.16.8".
  final String? appVersion;

  static const _platforms = {'android', 'ios', 'macos', 'windows', 'linux'};

  /// What the assistant accepts: starts with a digit, no spaces, short.
  static final _versionPattern = RegExp(r'^\d[0-9A-Za-z.+_-]{0,39}$');

  static String? _version(String? raw) {
    final version = raw?.trim();
    return version != null && _versionPattern.hasMatch(version)
        ? version
        : null;
  }

  /// Only the parts that are known; empty when none is.
  Map<String, String> toJson() => {
    'platform': ?platform,
    'osVersion': ?osVersion,
    'appVersion': ?appVersion,
  };
}
