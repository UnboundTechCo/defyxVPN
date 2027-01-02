import 'dart:io';

import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/data/android_apk_installer.dart';
import 'package:defyx_vpn/features/app_update/data/appimage_replacer.dart';
import 'package:defyx_vpn/features/app_update/data/macos_dmg_opener.dart';
import 'package:defyx_vpn/features/app_update/data/play_in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/data/sideload_install.dart';
import 'package:defyx_vpn/features/app_update/data/sideload_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/data/update_file_downloader.dart';
import 'package:defyx_vpn/features/app_update/data/windows_installer_runner.dart';
import 'package:defyx_vpn/features/app_update/domain/in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';
import 'package:defyx_vpn/features/app_update/domain/sideload_files.dart';
import 'package:defyx_vpn/features/app_update/domain/update_store_url.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The updater for the store this build was made for: Google Play builds
/// use Play's flow; the GitHub APK, Windows installer and AppImage download
/// and install themselves; every other build opens its store or download
/// page, as a repackaged copy does. [beforeInstall] runs before a desktop
/// installer replaces the app.
AppUpdater appUpdaterForThisBuild({
  required ISecureStorage storage,
  required Future<void> Function() beforeInstall,
}) {
  final buildType = GlobalVars.appBuildType;
  return AppUpdater(
    inApp: _gatewayFor(buildType, storage, beforeInstall),
    openStorePage: () => _openPage(updateStoreUrl(buildType)),
  );
}

InAppUpdateGateway? _gatewayFor(
  String buildType,
  ISecureStorage storage,
  Future<void> Function() beforeInstall,
) {
  // Android refuses our update over a repackaged copy, after the download.
  if (!AppIntegrity.isOfficial) return null;
  if (Platform.isAndroid && buildType == 'googlePlay') {
    return PlayInAppUpdateGateway();
  }
  final install = detectSideloadInstall(buildType);
  final installer = _installerFor(install);
  if (installer == null) return null;
  return SideloadUpdateGateway(
    findDownload: () => savedUpdateDownload(storage, install),
    installedVersion: () async =>
        parseAppVersion((await PackageInfo.fromPlatform()).version),
    updatesDirectory: updatesDirectory,
    fileExtension: sideloadFileExtension(install),
    downloader: UpdateFileDownloader(),
    installer: installer,
    // Android ends the tunnel itself when it replaces the app.
    beforeInstall: install == SideloadInstall.androidApk
        ? null
        : () => _disconnectAndSettle(beforeInstall),
  );
}

PackageInstaller? _installerFor(SideloadInstall install) {
  switch (install) {
    case SideloadInstall.androidApk:
      return const AndroidApkInstaller();
    case SideloadInstall.windowsInstaller:
      return WindowsInstallerRunner();
    case SideloadInstall.linuxAppImage:
      final path = appImagePath();
      return path == null ? null : AppImageReplacer(path);
    case SideloadInstall.macosDmg:
      return const MacDmgOpener();
    case SideloadInstall.none:
      return null;
  }
}

/// Windows and Linux reset the system proxy on a thread of their own once
/// the tunnel reports it stopped; quitting at once could skip that.
Future<void> _disconnectAndSettle(Future<void> Function() disconnect) async {
  await disconnect();
  await Future<void>.delayed(const Duration(seconds: 1));
}

Future<void> _openPage(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}
