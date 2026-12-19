import 'dart:io';

import 'package:flutter/services.dart';

class ElevationResult {
  const ElevationResult({required this.launched, this.process, this.error});

  final bool launched;
  final Process? process;
  final String? error;
}

class ElevatedLauncher {
  static const MethodChannel _vpnChannel = MethodChannel('com.defyx.vpn');

  static const List<String> _passthroughVariables = <String>[
    'DISPLAY',
    'XAUTHORITY',
    'WAYLAND_DISPLAY',
    'XDG_RUNTIME_DIR',
    'XDG_SESSION_TYPE',
    'DBUS_SESSION_BUS_ADDRESS',
    'GDK_BACKEND',
  ];

  static Future<ElevationResult> launch(List<String> arguments) {
    final String executable = Platform.resolvedExecutable;
    if (Platform.isLinux) return _launchLinux(executable, arguments);
    if (Platform.isWindows) return _launchWindows(executable, arguments);
    return Future.value(
      const ElevationResult(
        launched: false,
        error: 'elevation is not available on this platform',
      ),
    );
  }

  static Future<ElevationResult> _launchLinux(
    String executable,
    List<String> arguments,
  ) async {
    final List<String> environment = <String>[
      for (final String name in _passthroughVariables)
        if ((Platform.environment[name] ?? '').isNotEmpty)
          '$name=${Platform.environment[name]}',
    ];

    try {
      final Process process = await Process.start('pkexec', <String>[
        'env',
        ...environment,
        executable,
        ...arguments,
      ]);
      return ElevationResult(launched: true, process: process);
    } catch (error) {
      return ElevationResult(launched: false, error: '$error');
    }
  }

  static Future<ElevationResult> _launchWindows(
    String executable,
    List<String> arguments,
  ) async {
    final String argumentList = arguments.map(_quoteWindowsArgument).join(' ');
    late final String powershellError;
    try {
      final String command =
          r"$ErrorActionPreference = 'Stop'; "
          'try { '
          'Start-Process -FilePath ${_quote(executable)} '
          '-ArgumentList ${_quote(argumentList)} -Verb RunAs -WindowStyle Hidden; '
          'exit 0 '
          '} catch { '
          r'$exception = $_.Exception; '
          r'while ($null -ne $exception) { '
          r'if ($exception -is [System.ComponentModel.Win32Exception] '
          r'-and $exception.NativeErrorCode -eq 1223) { exit 1223 }; '
          r'$exception = $exception.InnerException '
          r'}; '
          r'[Console]::Error.WriteLine($_.ToString()); exit 1 '
          '}';
      final ProcessResult result = await Process.run('powershell', <String>[
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        command,
      ]);
      if (result.exitCode == 0) {
        return const ElevationResult(launched: true);
      }
      if (result.exitCode == 1223) {
        return const ElevationResult(
          launched: false,
          error: 'elevation was declined',
        );
      }

      final String message = result.stderr.toString().trim();
      powershellError = message.isEmpty
          ? 'PowerShell failed with exit code ${result.exitCode}'
          : 'PowerShell failed: $message';
    } catch (error) {
      powershellError = 'PowerShell could not be started: $error';
    }

    final ElevationResult fallback = await _launchWindowsFallback(
      executable,
      argumentList,
    );
    if (fallback.launched) return fallback;

    return ElevationResult(
      launched: false,
      error: '$powershellError; ${fallback.error}',
    );
  }

  static Future<ElevationResult> _launchWindowsFallback(
    String executable,
    String argumentList,
  ) async {
    try {
      final dynamic result = await _vpnChannel.invokeMethod<dynamic>(
        'RunAsAdmin',
        <String, String>{'path': executable, 'arguments': argumentList},
      );
      if (result is num && result > 32) {
        return const ElevationResult(launched: true);
      }

      return ElevationResult(
        launched: false,
        error: 'RunAsAdmin failed with ShellExecute result: $result',
      );
    } catch (error) {
      return ElevationResult(
        launched: false,
        error: 'RunAsAdmin failed: $error',
      );
    }
  }

  static String _quoteWindowsArgument(String value) {
    final StringBuffer quoted = StringBuffer('"');
    var backslashes = 0;
    for (final int codeUnit in value.codeUnits) {
      if (codeUnit == 0x5c) {
        backslashes++;
        continue;
      }
      if (codeUnit == 0x22) {
        quoted.write(_backslashes(backslashes * 2 + 1));
        quoted.write('"');
      } else {
        quoted.write(_backslashes(backslashes));
        quoted.writeCharCode(codeUnit);
      }
      backslashes = 0;
    }
    quoted.write(_backslashes(backslashes * 2));
    quoted.write('"');
    return quoted.toString();
  }

  static String _backslashes(int count) =>
      List<String>.filled(count, '\\').join();

  static String _quote(String value) => "'${value.replaceAll("'", "''")}'";
}
