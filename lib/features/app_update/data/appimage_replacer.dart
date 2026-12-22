import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';

/// Puts the new AppImage in place of the running one ([appImagePath], the
/// APPIMAGE variable) and starts it once this copy has quit. The running
/// copy keeps working from its mounted image until then.
class AppImageReplacer implements PackageInstaller {
  AppImageReplacer(this.appImagePath, {void Function()? quit})
    : _quit = quit ?? _exitApp;

  final String appImagePath;
  final void Function() _quit;

  /// GApplication lets one copy run: the new one waits for this one to go.
  static const relaunchDelay = '2';

  @override
  Future<InstallResult> install(String path) async {
    final staged = File('$appImagePath.update');
    try {
      // Copied next to the old file first: a rename on one file system
      // swaps it in one step, so a cut never leaves a broken app.
      await File(path).copy(staged.path);
      final chmod = await Process.run('chmod', ['755', staged.path]);
      if (chmod.exitCode != 0) throw FileSystemException('chmod failed');
      await staged.rename(appImagePath);
      await Process.start('sh', [
        '-c',
        'sleep $relaunchDelay; exec "\$0"',
        appImagePath,
      ], mode: ProcessStartMode.detached);
      _quit();
      return InstallResult.started;
    } catch (e) {
      // Not writable (e.g. in /opt): the download page is the way.
      AppLog.warning('AppImage update failed: ${e.runtimeType}');
      try {
        if (await staged.exists()) await staged.delete();
      } on FileSystemException {
        // Nothing to clean.
      }
      return InstallResult.failed;
    }
  }

  static void _exitApp() => exit(0);
}
