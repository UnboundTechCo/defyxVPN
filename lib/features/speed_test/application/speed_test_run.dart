import 'dart:math';

import 'package:defyx_vpn/features/speed_test/application/services/speed_test_samples.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:dio/dio.dart';

/// One speed test run. Cancelling it aborts its requests, and a cancelled run
/// never writes to the state again, so a stopped run can't leak values into
/// the next one.
class SpeedTestRun {
  final CancelToken cancelToken = CancelToken();
  final SpeedTestSamples samples = SpeedTestSamples();
  final String measurementId = (Random().nextDouble() * 1e16)
      .round()
      .toString();

  bool get isCancelled => cancelToken.isCancelled;

  void cancel() {
    if (!isCancelled) cancelToken.cancel();
  }
}

/// The screen step shown while measuring [type].
SpeedTestStep speedTestStepFor(MeasurementType type) {
  switch (type) {
    case MeasurementType.latency:
      return SpeedTestStep.loading;
    case MeasurementType.download:
      return SpeedTestStep.download;
    case MeasurementType.upload:
      return SpeedTestStep.upload;
  }
}

/// A test may start or keep running unless the VPN is changing state.
/// Not connected for any reason (off, failed, no internet, core down), it
/// measures the direct connection.
bool connectionValidForSpeedTest(ConnectionStatus status) =>
    status != ConnectionStatus.loading &&
    status != ConnectionStatus.analyzing &&
    status != ConnectionStatus.disconnecting;

/// Whether a running test must stop on going from [previous] to [next]: the
/// VPN started changing state, or the test's route (through the VPN or
/// direct) is gone.
bool speedTestInterrupted(ConnectionStatus? previous, ConnectionStatus next) =>
    !connectionValidForSpeedTest(next) ||
    (previous == ConnectionStatus.connected) !=
        (next == ConnectionStatus.connected);

/// Whether [step] is one of a running test.
bool speedTestRunning(SpeedTestStep step) =>
    step == SpeedTestStep.loading ||
    step == SpeedTestStep.download ||
    step == SpeedTestStep.upload;

/// What is sent to the results log for a finished run.
Map<String, dynamic> speedTestLogData(
  String measurementId,
  SpeedTestResult result,
  DateTime now,
) => {
  'measId': measurementId,
  'downloadMbps': result.downloadSpeed,
  'uploadMbps': result.uploadSpeed,
  'latencyMs': result.latency,
  'jitterMs': result.jitter,
  'packetLossPercent': result.packetLoss,
  'timestamp': now.toIso8601String(),
  'client': 'DefyxVPN-Flutter',
};
