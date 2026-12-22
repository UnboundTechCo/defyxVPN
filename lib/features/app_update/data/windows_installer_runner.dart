import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/package_installer.dart';

/// Runs the Inno Setup installer silently, as admin, and quits the app so
/// its files can be replaced. `/RELAUNCH=1` makes the installer start the
/// app again when it is done (windows/installer/defyx_vpn.iss).
class WindowsInstallerRunner implements PackageInstaller {
  WindowsInstallerRunner({void Function()? quit}) : _quit = quit ?? _exitApp;

  final void Function() _quit;

  static const arguments = [
    '/VERYSILENT',
    '/SUPPRESSMSGBOXES',
    '/NORESTART',
    '/CLOSEAPPLICATIONS',
    '/RELAUNCH=1',
  ];

  /// Windows' "the user cancelled the admin prompt".
  static const _cancelled = 1223;

  @override
  Future<InstallResult> install(String path) async {
    try {
      // Start-Process -Verb RunAs shows the admin prompt and returns once
      // the installer runs; Process.start can't raise elevation.
      final result = await Process.run('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        _command(path),
      ]);
      if (result.exitCode == _cancelled) return InstallResult.declined;
      if (result.exitCode != 0) {
        AppLog.warning('Update installer did not start: ${result.exitCode}');
        return InstallResult.failed;
      }
      _quit();
      return InstallResult.started;
    } catch (e) {
      AppLog.warning('Update installer did not start: ${e.runtimeType}');
      return InstallResult.failed;
    }
  }

  static String _command(String path) =>
      r"$ErrorActionPreference = 'Stop'; try { "
      'Start-Process -FilePath ${_quote(path)} '
      '-ArgumentList ${_quote(arguments.join(' '))} -Verb RunAs; exit 0 '
      r'} catch { $e = $_.Exception; while ($null -ne $e) { '
      r'if ($e -is [System.ComponentModel.Win32Exception] -and '
      r'$e.NativeErrorCode -eq 1223) { exit 1223 }; $e = $e.InnerException '
      '}; exit 1 }';

  /// A PowerShell single-quoted string: only ' needs doubling.
  static String _quote(String value) => "'${value.replaceAll("'", "''")}'";

  static void _exitApp() => exit(0);
}
