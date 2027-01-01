import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';

/// Opens the downloaded DMG so the user can replace the app.
class MacDmgOpener implements PackageInstaller {
  const MacDmgOpener();

  @override
  Future<InstallResult> install(String path) async {
    try {
      final result = await Process.run('open', [path]);
      if (result.exitCode != 0) {
        AppLog.warning('DMG open failed: ${result.exitCode}');
        return InstallResult.failed;
      }
      return InstallResult.started;
    } catch (e) {
      AppLog.warning('DMG open failed: ${e.runtimeType}');
      return InstallResult.failed;
    }
  }
}
