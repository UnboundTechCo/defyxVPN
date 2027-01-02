import 'dart:io';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/app_update/domain/sideload_files.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// How this copy was installed, for a [buildType] of `github`: only the
/// APK, the Windows installer, the AppImage and the macOS DMG can replace
/// themselves.
SideloadInstall detectSideloadInstall(String buildType) {
  if (buildType != 'github') return SideloadInstall.none;
  if (Platform.isAndroid) return SideloadInstall.androidApk;
  if (Platform.isWindows && _installedBySetup()) {
    return SideloadInstall.windowsInstaller;
  }
  if (Platform.isLinux && appImagePath() != null) {
    return SideloadInstall.linuxAppImage;
  }
  if (Platform.isMacOS) return SideloadInstall.macosDmg;
  return SideloadInstall.none;
}

/// The AppImage this copy runs from; null when it isn't one.
String? appImagePath() {
  final path = Platform.environment['APPIMAGE'];
  return path != null && path.isNotEmpty && File(path).existsSync()
      ? path
      : null;
}

/// Inno Setup leaves its uninstaller next to the app; the zip has none.
bool _installedBySetup() {
  final dir = File(Platform.resolvedExecutable).parent.path;
  return File('$dir${Platform.pathSeparator}unins000.exe').existsSync();
}

/// The saved FlowLine file for [install] on this device.
Future<UpdateDownload?> savedUpdateDownload(
  ISecureStorage storage,
  SideloadInstall install,
) async {
  final saved = await storage.readMap(apiVersionParametersKey);
  final abis = install == SideloadInstall.androidApk
      ? (await DeviceInfoPlugin().androidInfo).supportedAbis
      : const <String>[];
  return UpdateDownload.pick(
    saved['downloads'],
    sideloadFileKeys(install, androidAbis: abis),
  );
}

/// The app's folder for update files (Android: files/updates, which
/// UpdateInstallChannel's FileProvider shares with the installer).
Future<Directory> updatesDirectory() async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory('${support.path}${Platform.pathSeparator}updates');
  await dir.create(recursive: true);
  return dir;
}
