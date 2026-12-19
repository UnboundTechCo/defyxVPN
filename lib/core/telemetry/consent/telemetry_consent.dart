import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/analytics/desktop_analytics.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_reporter.dart';
import 'package:defyx_vpn/core/telemetry/crash/previous_crash_reports.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether usage statistics and crash reports are shared.
///
/// On unless the user turns it off, in Settings › Diagnostics & Experiments;
/// the privacy notice says so. In the EU, the EEA, the UK and Switzerland
/// (ConsentRegion) it starts off and the notice asks, with a checkbox. Only
/// a choice the user made is stored.
///
/// Firebase Analytics and Crashlytics start switched off (see the flags in
/// AndroidManifest.xml and Info.plist) and send nothing, not even their
/// settings requests, until [load] applies the choice at start-up. Firebase
/// Sessions follows Crashlytics. While the user has it off, nothing is sent
/// and reports kept on the device are deleted.
///
/// Windows and Linux apply the same preference to desktop crash reports and
/// analytics, and clear the pending crash reports and analytics ID on opt-out.
class TelemetryConsent {
  TelemetryConsent._();

  static const _key = 'telemetry_consent';

  static bool _granted = false;
  static bool _decided = false;

  /// On, and not a repackaged copy (AppIntegrity).
  static bool get isGranted =>
      _granted && (_isDesktop || AppIntegrity.isOfficial);

  /// Whether the user has made a choice, rather than having the default.
  static bool get isDecided => _decided;

  /// Without a stored choice: on, except where consent comes first.
  static bool get defaultGranted => !ConsentRegion.requiresOptIn;

  /// Whether the privacy notice asks, rather than only saying where to turn
  /// it off.
  static bool get asksConsent => isSupported && ConsentRegion.requiresOptIn;

  /// Pins the platform path in tests, which otherwise follow the host: the
  /// Linux CI runner would take the desktop path.
  @visibleForTesting
  static bool? isDesktopOverride;

  static bool get _isDesktop =>
      isDesktopOverride ?? (Platform.isWindows || Platform.isLinux);

  /// Android, iOS and macOS use Firebase SDKs. Windows and Linux offer
  /// sharing when the build has a crash endpoint or analytics configured.
  static bool get isSupported => _isDesktop
      ? DesktopAnalytics.isSupported || DesktopCrashReporter.isSupported
      : AppIntegrity.isOfficial;

  /// Reads the stored choice and applies it. Call once Firebase is ready,
  /// after ConsentRegion.detect.
  static Future<void> load(SharedPreferences? prefs) async {
    final stored = prefs?.getBool(_key);
    _decided = stored != null;
    _granted = stored ?? defaultGranted;
    await _apply(
      discardStored: discardOnLoad(decided: _decided, granted: _granted),
    );
  }

  /// Whether reports kept on the device are deleted at start-up: while the
  /// user has it off. Otherwise crashes recorded while it was off would pile
  /// up and be sent if they turned it on later. Until a user who is asked
  /// answers, they stay, to be sent if the answer is yes.
  @visibleForTesting
  static bool discardOnLoad({required bool decided, required bool granted}) =>
      decided && !granted;

  static Future<void> set(bool granted) async {
    _granted = granted;
    _decided = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, granted);
    } catch (e) {
      AppLog.error('Failed to store telemetry consent: $e');
    }
    await _apply(discardStored: !granted);
  }

  static Future<void> _apply({required bool discardStored}) async {
    if (_isDesktop) {
      await DesktopCrashReporter.instance.applyConsent(
        enabled: isGranted,
        discard: discardStored,
      );
      if (discardStored && DesktopAnalytics.isSupported) {
        await DesktopAnalytics.instance.reset();
      }
      await PreviousCrashReports.instance.poll();
      return;
    }
    // A repackaged copy: off, and nothing kept, whatever was chosen.
    final enabled = _granted && AppIntegrity.isOfficial;
    final discard = discardStored || !AppIntegrity.isOfficial;
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
        enabled,
      );
      if (discard) {
        await FirebaseCrashlytics.instance.deleteUnsentReports();
      }
    } catch (e) {
      AppLog.error('Failed to apply telemetry consent: $e');
    }
    await PreviousCrashReports.instance.poll();
  }
}
