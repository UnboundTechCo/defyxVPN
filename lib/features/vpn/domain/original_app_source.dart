/// Where people get the original app. The addresses are written here, not
/// read from .env: whoever repackages the app can edit that file without
/// touching the code.
enum OriginalAppSource {
  /// The APK of the latest release.
  github,

  googlePlay;

  static const _playPage =
      'https://play.google.com/store/apps/details?id=de.unboundtech.defyxvpn';
  static const _latestRelease =
      'https://github.com/UnboundTechCo/defyxVPN/releases/latest/download';

  /// The ABIs with an APK of their own; the universal one fits the others.
  static const _abis = {'arm64-v8a', 'armeabi-v7a', 'x86_64'};

  /// The address for a device that runs [abis], its preferred one first.
  String url(List<String> abis) => switch (this) {
    googlePlay => _playPage,
    github =>
      '$_latestRelease/DefyxVPN-Android-'
          '${abis.firstWhere(_abis.contains, orElse: () => 'universal')}.apk',
  };
}
