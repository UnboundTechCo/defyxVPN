import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/material.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';

/// go_router's popRoute force-unwraps the ShellRoute's navigator
/// (`_findCurrentNavigator`, still so upstream), which isn't built yet just
/// after a route change. A back press then threw "Null check operator used
/// on a null value". It counts as handled instead (so the app stays open);
/// the next press works.
class SafeBackButtonDispatcher extends RootBackButtonDispatcher {
  @override
  Future<bool> didPopRoute() async {
    try {
      return await super.didPopRoute();
    } catch (e, stack) {
      AppLog.error('Back press failed: $e');
      CrashReportingService().recordError(
        e,
        stack,
        reason: 'Back press failed (go_router popRoute)',
      );
      return true;
    }
  }
}
