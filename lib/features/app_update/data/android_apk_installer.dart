import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';
import 'package:flutter/services.dart';

/// Opens Android's package installer on the APK (UpdateInstallChannel.kt).
/// Android installs it only when it is signed with the same key as this app.
class AndroidApkInstaller implements PackageInstaller {
  const AndroidApkInstaller();

  static const _channel = MethodChannel('com.defyx.update');

  @override
  Future<InstallResult> install(String path) async {
    try {
      final result = await _channel.invokeMethod<String>('installApk', {
        'path': path,
      });
      return switch (result) {
        'started' => InstallResult.started,
        'needsPermission' => InstallResult.needsPermission,
        _ => InstallResult.failed,
      };
    } on PlatformException catch (e) {
      AppLog.warning('APK install failed: ${e.code}');
      return InstallResult.failed;
    }
  }
}
