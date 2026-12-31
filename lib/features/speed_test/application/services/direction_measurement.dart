import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/speed_test/application/services/live_speed_meter.dart';
import 'package:defyx_vpn/features/speed_test/application/services/throughput.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_exceptions.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Measures one direction of [run] over several connections at once, until
/// the time or the data of its [limits] is used up.
///
/// A connection that fails while it carries data ends the others too. What
/// was measured until then is the result if it is enough; if not, new
/// connections go on with the time and the data that are left.
abstract class DirectionMeasurement {
  DirectionMeasurement({
    required this.type,
    required this.limits,
    required this.client,
    required this.run,
    required this.onLiveSpeed,
  });

  final MeasurementType type;
  final DirectionLimits limits;
  final SpeedTestClient client;
  final SpeedTestRun run;

  /// Called with the smoothed live speed whenever it changes.
  final void Function(double mbps) onLiveSpeed;

  @protected
  final LiveSpeedMeter meter = LiveSpeedMeter();

  @protected
  final Throughput throughput = Throughput();

  final Stopwatch _clock = Stopwatch();
  int _used = 0;

  /// The time this direction has had open connections.
  @protected
  Duration get elapsed => _clock.elapsed;

  /// The data that may still be used, in bytes.
  @protected
  int get left => limits.bytes - _used;

  /// Transfers over [connections] open connections, until a limit is reached.
  /// Whatever is still on its way then is ended through [stop].
  @protected
  Future<void> transfer(int connections, CancelToken stop);

  /// The speed in Mbps of what was carried.
  @protected
  double get speed => throughput.speed();

  /// Counts [bytes] as used.
  @protected
  void use(int bytes) {
    _used += bytes;
    run.samples.transferredBytes += bytes;
  }

  /// The speed in Mbps; what a cancelled run returns means nothing.
  Future<double> measure() async {
    for (var failures = 0; !run.isCancelled;) {
      final stop = client.branch();
      try {
        final connections = await _open(stop);
        meter.beginRequest();
        _clock.start();
        await transfer(connections, stop);
        break;
      } catch (e) {
        _clock.stop();
        if (run.isCancelled) break;
        run.samples.requestFailures++;
        AppLog.error('Speed test ${type.name} failed: $e');
        if (throughput.time >= SpeedMeasurementConfig.minMeasuredTime) break;
        if (++failures >= SpeedMeasurementConfig.maxConsecutiveFailures) {
          throw SpeedTestException(
            'Network connection lost during the ${type.name} test.',
          );
        }
      } finally {
        stop.cancel();
      }
      await Future<void>.delayed(SpeedMeasurementConfig.transferGap);
    }
    if (!run.isCancelled) {
      AppLog.debug(
        'Speed test ${type.name}: ${speed.toStringAsFixed(2)} Mbps, '
        '$_used bytes in ${elapsed.inMilliseconds} ms',
      );
    }
    return speed;
  }

  /// Opens the connections, so that their handshakes don't count as slow
  /// transfer, and returns how many there are. One that doesn't open in time
  /// is left out.
  Future<int> _open(CancelToken stop) async {
    final opened = await Future.wait([
      for (var i = 0; i < limits.connections; i++)
        client
            .measureLatency(run.measurementId, stop: stop)
            .timeout(SpeedMeasurementConfig.latencyTimeout)
            .then((_) => true, onError: (_) => false),
    ]);
    final count = opened.where((isOpen) => isOpen).length;
    run.samples
      ..requestAttempts += limits.connections
      ..requestFailures += limits.connections - count;
    if (count == 0) throw const SpeedTestException('No connection opened.');
    return count;
  }
}
