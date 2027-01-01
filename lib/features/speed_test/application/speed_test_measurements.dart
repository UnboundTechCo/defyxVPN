import 'package:defyx_vpn/features/speed_test/application/services/direction_measurement.dart';
import 'package:defyx_vpn/features/speed_test/application/services/download_measurement.dart';
import 'package:defyx_vpn/features/speed_test/application/services/latency_measurement_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/results_calculator_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/upload_measurement.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';

/// Runs the measurements of one [SpeedTestRun] in order (latency, then
/// download, then upload) and publishes the step, the live speed and the
/// results through [read] and [write]. [write] drops what a cancelled run
/// sends.
class SpeedTestMeasurements {
  SpeedTestMeasurements({
    required SpeedTestRun run,
    required SpeedTestClient client,
    required Stopwatch liveUpdateClock,
    required SpeedTestState Function() read,
    required void Function(SpeedTestState) write,
  }) : _run = run,
       _client = client,
       _liveUpdateClock = liveUpdateClock,
       _read = read,
       _write = write;

  final SpeedTestRun _run;
  final SpeedTestClient _client;
  final Stopwatch _liveUpdateClock;
  final SpeedTestState Function() _read;
  final void Function(SpeedTestState) _write;

  Future<void> runAll() async {
    _enter(MeasurementType.latency);
    await LatencyMeasurementService(
      client: _client,
      measurementId: _run.measurementId,
      samples: _run.samples,
      isCancelled: () => _run.isCancelled,
      onSample: _publishResult,
    ).run();

    await _measure(
      DownloadMeasurement(
        client: _client,
        run: _run,
        onLiveSpeed: _publishLiveSpeed,
      ),
      (mbps) => _run.samples.downloadMbps = mbps,
    );
    await _measure(
      UploadMeasurement(
        client: _client,
        run: _run,
        onLiveSpeed: _publishLiveSpeed,
        roundTrip: Duration(
          milliseconds: ResultsCalculatorService.medianLatency(_run.samples),
        ),
      ),
      (mbps) => _run.samples.uploadMbps = mbps,
    );
  }

  Future<void> _measure(
    DirectionMeasurement direction,
    void Function(double mbps) keep,
  ) async {
    if (_run.isCancelled) return;
    _enter(direction.type);
    final mbps = await direction.measure();
    if (_run.isCancelled) return;
    keep(mbps);
    _publishResult();
    // The final value stays for a moment, so the big number ends on the
    // same value as the result below it.
    _write(_read().copyWith(currentSpeed: mbps));
    await Future<void>.delayed(SpeedMeasurementConfig.phaseResultHold);
  }

  /// Shows the step of [type], with nothing measured yet.
  void _enter(MeasurementType type) {
    _liveUpdateClock
      ..stop()
      ..reset();
    _write(_read().copyWith(step: speedTestStepFor(type), currentSpeed: 0.0));
  }

  void _publishResult() {
    _write(
      _read().copyWith(
        result: ResultsCalculatorService.calculate(_run.samples),
      ),
    );
  }

  /// Limits live updates to a few per second; the gauge animates in between.
  void _publishLiveSpeed(double mbps) {
    if (_liveUpdateClock.isRunning &&
        _liveUpdateClock.elapsed < SpeedMeasurementConfig.liveSpeedUiInterval) {
      return;
    }
    _liveUpdateClock
      ..reset()
      ..start();
    _write(_read().copyWith(currentSpeed: mbps));
  }
}
