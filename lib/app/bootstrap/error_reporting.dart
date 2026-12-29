import 'dart:io';

import 'package:defyx_vpn/app/bootstrap/start_steps.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Sends uncaught errors to Crashlytics on Android and Apple systems and
/// records them locally and via the crash intake on Windows and Linux.
Future<void> setUpErrorReporting(StartSteps steps) async {
  if (Platform.isWindows || Platform.isLinux) {
    FlutterError.onError = (errorDetails) {
      DesktopErrorLogger().logError(
        'FlutterError',
        errorDetails.exception,
        errorDetails.stack,
      );
      CrashReportingService().recordFlutterFatalError(errorDetails);
      FlutterError.presentError(errorDetails);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      DesktopErrorLogger().logError('PlatformDispatcher', error, stack);
      CrashReportingService().recordError(error, stack, fatal: true);
      return true;
    };
    return;
  }

  await steps.run(
    'Firebase',
    () => Firebase.initializeApp(
      name: "defyx-vpn",
      options: DefaultFirebaseOptions.currentPlatform,
    ),
  );

  FlutterError.onError = (errorDetails) {
    // A picture that failed to download (an ad banner on a dropped or
    // filtered connection, after its widget was gone) is not a crash: the
    // app carries on without it. Kept as a non-fatal.
    if (errorDetails.library == 'image resource service') {
      _crashlytics?.recordFlutterError(errorDetails);
    } else {
      _crashlytics?.recordFlutterFatalError(errorDetails);
    }
    // Also print to console in debug mode
    FlutterError.presentError(errorDetails);
  };

  // Pass all uncaught asynchronous errors to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    _crashlytics?.recordError(error, stack, fatal: true);
    return true;
  };
}

/// Null until Firebase is ready, which can be after the app started: asking
/// for it earlier throws, inside the error handlers above.
FirebaseCrashlytics? get _crashlytics {
  try {
    return FirebaseCrashlytics.instance;
  } catch (_) {
    return null;
  }
}
