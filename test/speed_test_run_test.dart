import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each measurement shows its step', () {
    expect(speedTestStepFor(MeasurementType.latency), SpeedTestStep.loading);
    expect(speedTestStepFor(MeasurementType.download), SpeedTestStep.download);
    expect(speedTestStepFor(MeasurementType.upload), SpeedTestStep.upload);
  });

  test('a test runs unless the VPN is changing state', () {
    const changing = {
      ConnectionStatus.loading,
      ConnectionStatus.analyzing,
      ConnectionStatus.disconnecting,
    };
    for (final status in ConnectionStatus.values) {
      expect(connectionValidForSpeedTest(status), !changing.contains(status));
    }
  });

  test('not connected after a failed connect still runs the test', () {
    expect(connectionValidForSpeedTest(ConnectionStatus.error), isTrue);
    expect(connectionValidForSpeedTest(ConnectionStatus.noInternet), isTrue);
    expect(connectionValidForSpeedTest(ConnectionStatus.coreDown), isTrue);
  });

  test('a running test stops when its route changes', () {
    const c = ConnectionStatus.connected;
    const d = ConnectionStatus.disconnected;
    const e = ConnectionStatus.error;
    expect(speedTestInterrupted(c, e), isTrue);
    expect(speedTestInterrupted(d, c), isTrue);
    expect(speedTestInterrupted(d, ConnectionStatus.loading), isTrue);
    expect(speedTestInterrupted(d, e), isFalse);
    expect(speedTestInterrupted(c, c), isFalse);
  });

  test('running steps', () {
    expect(speedTestRunning(SpeedTestStep.loading), isTrue);
    expect(speedTestRunning(SpeedTestStep.download), isTrue);
    expect(speedTestRunning(SpeedTestStep.upload), isTrue);
    expect(speedTestRunning(SpeedTestStep.ready), isFalse);
  });

  test('log data keeps its keys', () {
    final data = speedTestLogData(
      'm1',
      const SpeedTestResult(),
      DateTime.utc(2026, 1, 2, 3, 4, 5),
    );
    expect(data.keys, [
      'measId',
      'downloadMbps',
      'uploadMbps',
      'latencyMs',
      'jitterMs',
      'packetLossPercent',
      'timestamp',
      'client',
    ]);
    expect(data['measId'], 'm1');
    expect(data['timestamp'], '2026-01-02T03:04:05.000Z');
    expect(data['client'], 'DefyxVPN-Flutter');
  });

  test('a run cancels once and gets a numeric id', () {
    final run = SpeedTestRun();
    expect(run.isCancelled, isFalse);
    run
      ..cancel()
      ..cancel();
    expect(run.isCancelled, isTrue);
    expect(int.tryParse(run.measurementId), isNotNull);
  });
}
