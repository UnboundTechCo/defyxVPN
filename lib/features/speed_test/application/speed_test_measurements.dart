import 'package:defyx_vpn/features/speed_test/application/services/bandwidth_measurement_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/latency_measurement_service.dart';
import 'package:defyx_vpn/features/speed_test/application/services/results_calculator_service.dart';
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
    final run = _run;
    final latency = LatencyMeasurementService(
      client: _client,
      measurementId: run.measurementId,
      samples: run.samples,
      isCancelled: () => run.isCancelled,
      onSample: _publishResult,
    );

    MeasurementType? phase;
    BandwidthMeasurementService? bandwidth;

    for (final step in SpeedMeasurementConfig.measurements) {
      if (run.isCancelled) return;

      if (step.type != phase) {
        if (phase != null) await _endPhase(phase);
        if (run.isCancelled) return;

        phase = step.type;
        bandwidth = phase == MeasurementType.latency
            ? null
            : BandwidthMeasurementService(
                type: phase,
                client: _client,
                measurementId: run.measurementId,
                samples: run.samples,
                isCancelled: () => run.isCancelled,
                onLiveSpeed: _publishLiveSpeed,
                onSample: _publishResult,
              );
        _liveUpdateClock
          ..stop()
          ..reset();
        _write(
          _read().copyWith(step: speedTestStepFor(phase), currentSpeed: 0.0),
        );
      }

      if (bandwidth == null) {
        await latency.run(step);
      } else {
        await bandwidth.run(step);
      }
    }

    if (phase != null && !run.isCancelled) await _endPhase(phase);
  }

  /// Shows the final value of a direction for a moment, so the big number
  /// ends on the same value as the result below it.
  Future<void> _endPhase(MeasurementType phase) async {
    if (phase == MeasurementType.latency) return;
    final result = _read().result;
    _write(
      _read().copyWith(
        currentSpeed: phase == MeasurementType.download
            ? result.downloadSpeed
            : result.uploadSpeed,
      ),
    );
    await Future<void>.delayed(SpeedMeasurementConfig.phaseResultHold);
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
