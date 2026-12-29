import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_process.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/vpn/data/app_traffic.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/analytics/usage_count.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:defyx_vpn/app/app.dart';
import 'package:defyx_vpn/app/bootstrap/error_reporting.dart';
import 'package:defyx_vpn/app/bootstrap/start_steps.dart';
import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/app/ports/app_vpn_ui.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/core/telemetry/crash/previous_crash_reports.dart';

void main(List<String> arguments) async {
  const lastAppVersionKey = 'last_app_version';

  WidgetsFlutterBinding.ensureInitialized();

  if (TunnelProcess.matches(arguments)) {
    await TunnelProcess.run(arguments);
    return;
  }

  // Nothing shows until runApp, so a stuck step must not hold it up.
  final steps = StartSteps();

  if (Platform.isAndroid) {
    await steps.run(
      'edge to edge',
      () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
    );
  }

  // Silence Dart console logging in release builds.
  // Debug builds keep logs so developers can still trace issues.
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  await dotenv.load();

  // Error reporting comes first, so the rest of start-up is covered too.
  // (Firebase needs the .env values.)
  await setUpErrorReporting(steps);

  // While connected, the app's own HTTP goes through the VPN.
  AppTraffic.install();

  // Detect Android TV so the UI can show D-pad focus from the first frame.
  await steps.run('TV detection', TvSupport.init);

  // Settings, waited for without a limit: they hold the user's choice about
  // statistics, which starting without them would ignore.
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    AppLog.error('Failed to load SharedPreferences: $e');
    await DesktopErrorLogger().logError('SharedPreferences.getInstance', e);
  }

  // Before anything else writes preferences: tells a fresh install from an
  // update, for the anonymous user count.
  await steps.run('install state', () => UsageCount.recordInstallState(prefs));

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
      AppLog.error('Failed to run version-gated cache clear: $e');
      await DesktopErrorLogger().logError('VersionGatedCacheClear', e);
    }
  }

  // Note: VPN cache directory will be initialized after app starts
  // because native channel handler is not ready yet during main()
  // Initialize cache directory for VPN core
  final vpnCacheDir =
      await steps.run('core directory', VpnBridge().getSharedDirectory) ?? '';
  if (vpnCacheDir.isNotEmpty) {
    await steps.run('core cache', () => VpnBridge().setCacheDir(vpnCacheDir));
  }

  // Copies send no reports. Debug builds have the developer's key.
  await steps.run(
    'signing check',
    () => AppIntegrity.check(
      signers: Platform.isAndroid && !kDebugMode
          ? VpnBridge().getSigningCertificates
          : null,
    ),
  );

  // Analytics and crash reports are on unless the user turned them off in
  // Settings, or, in the EU, EEA, UK and Switzerland, until the user agrees.
  // While off, crashes recorded on the device are deleted.
  await ConsentRegion.detect();
  await steps.run('telemetry', () => TelemetryConsent.load(prefs));

  // A Go crash in the last run, which setCacheDir has just moved aside, and
  // an exception of the iOS/macOS tunnel extension.
  unawaited(PreviousCrashReports.instance.start(vpnCacheDir));

  // Only lock orientation on mobile devices, not on Android TV
  if (Platform.isAndroid || Platform.isIOS) {
    // Check if running on Android TV by checking screen size will be done in app
    // For now, we'll set orientation based on platform detection
    await steps.run(
      'orientations',
      () => SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]),
    );
  }

  final appPrefs = prefs ?? await SharedPreferences.getInstance();
  // Run app in same zone as ensureInitialized
  runApp(
    ProviderScope(
      overrides: [
        languageProvider.overrideWith(() => LanguageNotifier(appPrefs)),
        hapticsProvider.overrideWith(() => HapticsNotifier(appPrefs)),
        currentRouteOverride,
        appVpnUiOverride,
        ...appFeatureUiOverrides,
      ],
      child: const App(),
    ),
  );
  unawaited(steps.reportLate());
}
