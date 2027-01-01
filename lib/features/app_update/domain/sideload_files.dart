/// How this copy of the app was installed, for picking its update file.
enum SideloadInstall {
  /// An APK from GitHub or Telegram.
  androidApk,

  /// Windows, through the Inno Setup installer.
  windowsInstaller,

  /// Linux, run as an AppImage.
  linuxAppImage,

  /// macOS, installed from the macOS DMG.
  macosDmg,

  /// Anything the app can't replace itself: the Windows zip, a .deb or
  /// .rpm, the stores.
  none,
}

/// The FlowLine `files` keys that fit this install, best first. On Android
/// [androidAbis] is the device's ABIs, preferred first.
List<String> sideloadFileKeys(
  SideloadInstall install, {
  List<String> androidAbis = const [],
}) => switch (install) {
  SideloadInstall.androidApk => [
    for (final abi in androidAbis) 'android-$abi',
    'android-universal',
  ],
  SideloadInstall.windowsInstaller => ['windows-x64-installer'],
  SideloadInstall.linuxAppImage => ['linux-x64-appimage'],
  SideloadInstall.macosDmg => ['macos-arm64-dmg'],
  SideloadInstall.none => const [],
};

/// The extension the downloaded file is saved with.
String sideloadFileExtension(SideloadInstall install) => switch (install) {
  SideloadInstall.androidApk => 'apk',
  SideloadInstall.windowsInstaller => 'exe',
  SideloadInstall.linuxAppImage => 'AppImage',
  SideloadInstall.macosDmg => 'dmg',
  SideloadInstall.none => 'bin',
};
