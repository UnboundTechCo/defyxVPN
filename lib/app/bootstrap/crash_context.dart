import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/reported_methods_settings.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a crash report says about the app beyond its stack trace.
///
/// Custom keys hold the state at the moment of the crash (connection status
/// and method, screen, app state, premium, build type, TV). Log lines, the
/// last 64 KB of a session, show the steps that led up to it. Only the app's
/// own state: no addresses, accounts or traffic.
///
/// Written straight to Crashlytics either way: keys and logs only travel
/// inside reports, which are sent only while sharing is on and deleted while
/// it's off (TelemetryConsent). Windows and Linux
/// have no Crashlytics, and their analytics exceptions carry no context.
class CrashContext {
  CrashContext._();

  static AppLifecycleListener? _lifecycle;

  static bool get _supported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS);

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    if (!_supported) return;

    _setKey('build_type', GlobalVars.appBuildType);
    _setKey('tv', TvSupport.isTv);
    _setKey('locale', Platform.localeName);

    ref.listenManual(conn.connectionStateProvider.select((s) => s.status), (
      previous,
      status,
    ) {
      _setKey('connection_status', status.name);
      if (previous != null) {
        _log('connection: ${previous.name} -> ${status.name}');
      }
    }, fireImmediately: true);
    ref.listenManual(groupStateProvider.select((s) => s.groupName), (
      previous,
      label,
    ) {
      if (label.isEmpty || label == previous) return;
      final method = ref.read(settingsProvider).reportedMethod(label);
      _setKey('connection_method', method);
      _log('method: $method');
    }, fireImmediately: true);
    ref.listenManual(currentRouteProvider, (previous, route) {
      // The path only: a query can carry more than the screen.
      final screen = Uri.tryParse(route)?.path ?? route;
      _setKey('screen', screen);
      _log('screen: $screen');
    }, fireImmediately: true);
    ref.listenManual(premiumStatusProvider, (_, premium) {
      _setKey('premium', premium?.toString() ?? 'unknown');
    }, fireImmediately: true);

    _lifecycle ??= AppLifecycleListener(
      onStateChange: (state) {
        _setKey('app_state', state.name);
        _log('app: ${state.name}');
      },
    );
  }

  // Never throws: FirebaseCrashlytics.instance itself throws when Firebase
  // didn't start, and this runs in the app's initState.
  static void _setKey(String key, Object value) {
    try {
      FirebaseCrashlytics.instance.setCustomKey(key, value).catchError((
        Object e,
      ) {
        AppLog.error('Failed to set crash key $key: $e');
      });
    } catch (e) {
      AppLog.error('Failed to set crash key $key: $e');
    }
  }

  static void _log(String message) {
    try {
      FirebaseCrashlytics.instance.log(message).catchError((Object e) {
        AppLog.error('Failed to add crash log line: $e');
      });
    } catch (e) {
      AppLog.error('Failed to add crash log line: $e');
    }
  }
}
