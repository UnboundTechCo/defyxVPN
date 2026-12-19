import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/results_calculator_service.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_measurements.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final speedTestProvider = NotifierProvider<SpeedTestNotifier, SpeedTestState>(
  SpeedTestNotifier.new,
);

class SpeedTestNotifier extends Notifier<SpeedTestState> {
  final AlertService _alertService = AlertService();
  final Stopwatch _liveUpdateClock = Stopwatch();
  SpeedTestRun? _run;
  ProviderSubscription<ConnectionState>? _connectionSubscription;
  bool _disposed = false;

  @override
  SpeedTestState build() {
    _alertService.init();
    ref.onDispose(() {
      _disposed = true;
      _cancelRun();
      _stopConnectionMonitoring();
    });
    return const SpeedTestState();
  }

  void stopAndResetTest() {
    _cancelRun();
    _stopConnectionMonitoring();
    state = const SpeedTestState();
    AppLog.debug('Speed test stopped and reset');
  }

  Future<void> startTest() async {
    _cancelRun();
    final run = SpeedTestRun();
    _run = run;
    AppLog.debug('Cloudflare speed test started');

    state = const SpeedTestState(step: SpeedTestStep.loading);
    _startConnectionMonitoring();

    SpeedTestClient? client;
    try {
      client = await SpeedTestClient.create(
        cancelToken: run.cancelToken,
        routeThroughVpnProxy: _shouldUseVpnProxy(),
      );
      await SpeedTestMeasurements(
        run: run,
        client: client,
        liveUpdateClock: _liveUpdateClock,
        read: () => state,
        write: (next) => _setState(run, next),
      ).runAll();
      if (run.isCancelled) return;

      _stopConnectionMonitoring();
      final result = _finish(run);

      final loggingClient = client;
      client = null;
      unawaited(
        loggingClient
            .logResults(
              speedTestLogData(run.measurementId, result, DateTime.now()),
            )
            .whenComplete(loggingClient.close),
      );
    } catch (e) {
      if (run.isCancelled) return;
      AppLog.error('Speed test error: $e');
      _alertService.error();
      state = state.copyWith(
        errorType: SpeedTestErrorType.testFailed,
        step: SpeedTestStep.ready,
        isConnectionStable: false,
        currentSpeed: 0.0,
        hadError: true,
      );
    } finally {
      client?.close();
      if (identical(_run, run)) _stopConnectionMonitoring();
    }
  }

  void completeTest() {
    state = state.copyWith(
      step: SpeedTestStep.ready,
      clearErrorMessage: !state.hadError,
      hadError: false,
    );
  }

  void _cancelRun() {
    _run?.cancel();
    _run = null;
  }

  /// Android keeps the app's own traffic outside the tunnel, and Dart's HTTP
  /// client ignores the system proxy used on Windows and Linux. On those
  /// platforms the test only goes through the VPN via the core's local proxy.
  /// On iOS and macOS the packet tunnel already carries the app's traffic.
  bool _shouldUseVpnProxy() {
    final connected =
        ref.read(connectionStateProvider).status == ConnectionStatus.connected;
    return connected &&
        (Platform.isAndroid || Platform.isWindows || Platform.isLinux);
  }

  void _startConnectionMonitoring() {
    _connectionSubscription?.close();
    _connectionSubscription = ref.listen<ConnectionState>(
      connectionStateProvider,
      (previous, next) {
        final status = next.status;
        AppLog.debug('Connection status during test: $status');

        if (!connectionValidForSpeedTest(status) &&
            speedTestRunning(state.step)) {
          AppLog.warning(
            'Connection became invalid during speed test, stopping...',
          );
          stopAndResetTest();
        }
      },
    );
  }

  void _stopConnectionMonitoring() {
    _connectionSubscription?.close();
    _connectionSubscription = null;
  }

  void _setState(SpeedTestRun run, SpeedTestState next) {
    if (run.isCancelled || _disposed) return;
    state = next;
  }

  SpeedTestResult _finish(SpeedTestRun run) {
    final result = ResultsCalculatorService.calculate(run.samples);
    final stable = ResultsCalculatorService.isStable(result, run.samples);
    AppLog.error(
      'Speed test completed: '
      'download ${result.downloadSpeed.toStringAsFixed(2)} Mbps, '
      'upload ${result.uploadSpeed.toStringAsFixed(2)} Mbps, '
      'ping ${result.ping} ms, latency ${result.latency} ms, '
      'jitter ${result.jitter} ms, '
      'failed requests ${run.samples.requestFailures}/${run.samples.requestAttempts}, '
      'stable: $stable',
    );

    if (!stable) _alertService.error();
    state = state.copyWith(
      step: SpeedTestStep.ready,
      result: result,
      currentSpeed: 0.0,
      testCompleted: true,
      isConnectionStable: stable,
      errorType: stable ? null : SpeedTestErrorType.connectionUnstable,
      clearErrorMessage: stable,
      hadError: !stable,
    );
    return result;
  }
}
