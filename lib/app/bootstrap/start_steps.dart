import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:flutter/foundation.dart';

/// The steps main() waits for before it draws the app.
///
/// Until the first frame the window is empty, and black in dark mode, and a
/// step that never answers leaves it that way until the user closes the app.
/// That is the likely cause of a black screen seen on Android after Google
/// Play updated and restarted the app. So no step may hold up the app for
/// longer than [limit]: the app starts without it, and the step itself runs
/// on and still takes effect when it is done.
///
/// Only for steps the app can start without.
class StartSteps {
  StartSteps({
    this.limit = const Duration(seconds: 5),
    @visibleForTesting this.report = _toCrashReports,
  });

  /// Generous, for slow phones and TV boxes: only a stuck step takes longer.
  final Duration limit;

  final Future<void> Function(StartStepsLate late) report;

  final _late = <String>[];

  /// Runs [step] and answers with its result, or null when it failed or is
  /// not done within [limit].
  Future<T?> run<T>(String name, Future<T> Function() step) async {
    try {
      return await step()
          .then<T?>((value) => value)
          .timeout(
            limit,
            onTimeout: () {
              _late.add(name);
              AppLog.warning('Start-up goes on without "$name"');
              return null;
            },
          );
    } catch (e) {
      AppLog.error('Start-up step "$name" failed: $e');
      await DesktopErrorLogger().logError(name, e);
      return null;
    }
  }

  /// Once the app runs: tells the crash reports which steps were late, so a
  /// slow start on a user's device names its cause.
  Future<void> reportLate() async {
    if (_late.isNotEmpty) await report(StartStepsLate(List.of(_late)));
  }

  static Future<void> _toCrashReports(StartStepsLate late) =>
      CrashReportingService().recordError(
        late,
        StackTrace.empty,
        reason: 'Start-up went on without a step',
      );
}

/// The start-up steps that did not answer in time.
class StartStepsLate implements Exception {
  const StartStepsLate(this.steps);

  final List<String> steps;

  @override
  String toString() => 'Late at start-up: ${steps.join(', ')}';
}
