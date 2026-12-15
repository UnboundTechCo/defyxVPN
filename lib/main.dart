import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:defyx_vpn/firebase_options.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_process.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/vpn/data/app_traffic.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:defyx_vpn/app/app.dart';
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/app/ports/app_vpn_ui.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/core/telemetry/crash/core_crash_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/tunnel_crash_log.dart';

void main(List<String> arguments) async {
  const lastAppVersionKey = 'last_app_version';

  WidgetsFlutterBinding.ensureInitialized();

  if (TunnelProcess.matches(arguments)) {
    await TunnelProcess.run(arguments);
    return;
  }

  // Silence Dart console logging in release builds.
  // Debug builds keep logs so developers can still trace issues.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  await dotenv.load();

  // Error reporting comes first, so the rest of start-up is covered too.
  // (Firebase needs the .env values.)
  await _setUpErrorReporting();

  // While connected, the app's own HTTP goes through the VPN.
  AppTraffic.install();

  // Detect Android TV so the UI can show D-pad focus from the first frame.
  await TvSupport.init();

  // Initialize language provider
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('Failed to load SharedPreferences: $e');
    await DesktopErrorLogger().logError('SharedPreferences.getInstance', e);
  }

  // Before anything else writes preferences: tells a fresh install from an
  // update, for the anonymous user count.
  await UsageCount.recordInstallState(prefs);

  // On Windows/Linux, the native VPN engine cache can hold data from an older
  // app version that the current version can't parse. Clear it on upgrade so
  // stale cache never blocks startup (any cached offline flowline is refetched).
  if (prefs != null && (Platform.isWindows || Platform.isLinux)) {
    try {
      final currentVersion = (await PackageInfo.fromPlatform()).version;
      final lastVersion = prefs.getString(lastAppVersionKey);
      if (lastVersion != null && lastVersion != currentVersion) {
        await VpnBridge().clearVpnCache();
      }
      await prefs.setString(lastAppVersionKey, currentVersion);
    } catch (e) {
      debugPrint('Failed to run version-gated cache clear: $e');
      await DesktopErrorLogger().logError('VersionGatedCacheClear', e);
    }
  }

  // Note: VPN cache directory will be initialized after app starts
  // because native channel handler is not ready yet during main()
  // Initialize cache directory for VPN core
  String vpnCacheDir = '';
  try {
    vpnCacheDir = await VpnBridge().getSharedDirectory();
    await VpnBridge().setCacheDir(vpnCacheDir);
  } catch (e) {
    debugPrint('Failed to set cache directory: $e');
    await DesktopErrorLogger().logError('setCacheDir', e);
  }

  // Repackaged copies of the app don't report (AppIntegrity).
  await AppIntegrity.check(
    signers: Platform.isAndroid ? VpnBridge().getSigningCertificates : null,
  );

  // Analytics and crash reports are on unless the user turned them off in
  // Settings, or, in the EU, EEA, UK and Switzerland, until the user agrees.
  // While off, crashes recorded on the device are deleted.
  await ConsentRegion.detect();
  await TelemetryConsent.load(prefs);

  // A Go crash in the last run, which setCacheDir has just moved aside, and
  // an exception of the iOS/macOS tunnel extension.
  await CoreCrashLog.reportPrevious(vpnCacheDir);
  await TunnelCrashLog.reportPrevious(vpnCacheDir);

  // Only lock orientation on mobile devices, not on Android TV
  if (Platform.isAndroid || Platform.isIOS) {
    // Check if running on Android TV by checking screen size will be done in app
    // For now, we'll set orientation based on platform detection
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (e) {
      debugPrint('Could not set orientations: $e');
    }
  }

  prefs ??= await SharedPreferences.getInstance();
  final languageNotifier = LanguageNotifier(prefs);
  final hapticsNotifier = HapticsNotifier(prefs);

  // Run app in same zone as ensureInitialized
  runApp(
    ProviderScope(
      overrides: [
        languageProvider.overrideWith((ref) => languageNotifier),
        hapticsProvider.overrideWith((ref) => hapticsNotifier),
        currentRouteOverride,
        appVpnUiOverride,
        ...appFeatureUiOverrides,
      ],
      child: const App(),
    ),
  );
}

/// Sends uncaught errors to Crashlytics (Android, iOS, macOS) or, on Windows
/// and Linux, to the local log and, while sharing is on, to analytics as
/// `exception` events (DesktopAnalytics; the Firebase SDKs don't exist there).
Future<void> _setUpErrorReporting() async {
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

  await Firebase.initializeApp(
    name: "defyx-vpn",
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError = (errorDetails) {
    // A picture that failed to download (an ad banner on a dropped or
    // filtered connection, after its widget was gone) is not a crash: the
    // app carries on without it. Kept as a non-fatal.
    if (errorDetails.library == 'image resource service') {
      FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
    } else {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    }
    // Also print to console in debug mode
    FlutterError.presentError(errorDetails);
  };

  // Pass all uncaught asynchronous errors to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}
