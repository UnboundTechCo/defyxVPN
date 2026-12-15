import 'dart:io';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:defyx_vpn/core/telemetry/crash/core_crash_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_file.dart';

/// An uncaught Objective-C exception in the iOS/macOS tunnel extension,
/// which has no Crashlytics. TunnelCrashRecorder (PacketTunnelProvider.swift)
/// writes it to the app group's directory, shared with the app; this reports
/// it on the app's next start, like [CoreCrashLog].
class TunnelCrashLog {
  TunnelCrashLog._();

  static const fileName = 'tunnel-exception.log';

  static Future<void> reportPrevious(String cacheDir) async {
    if (!Platform.isIOS && !Platform.isMacOS) return;
    final text = await takeCrashFile(cacheDir, fileName);
    if (text == null) return;
    final summary = text.split('\n').first;
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.log('Tunnel extension exception:\n$text');
      await crashlytics.recordError(
        TunnelCrash(summary),
        StackTrace.empty,
        reason: 'The tunnel extension crashed in an earlier run',
        fatal: true,
      );
    } catch (e) {
      debugPrint('Failed to report the tunnel extension crash: $e');
    }
  }
}

/// An uncaught exception of the tunnel extension; see [TunnelCrashLog].
class TunnelCrash implements Exception {
  TunnelCrash(this.message);

  final String message;

  @override
  String toString() => message;
}
