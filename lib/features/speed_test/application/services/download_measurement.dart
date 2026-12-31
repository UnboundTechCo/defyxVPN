import 'package:defyx_vpn/features/speed_test/application/services/direction_measurement.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_exceptions.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:dio/dio.dart';

/// Measures how fast data arrives.
///
/// The connections share the data limit and none asks for more than its
/// share, so even a server that goes on after the end can't exceed it.
class DownloadMeasurement extends DirectionMeasurement {
  DownloadMeasurement({
    required super.client,
    required super.run,
    required super.onLiveSpeed,
    super.limits = SpeedMeasurementConfig.download,
  }) : super(type: MeasurementType.download);

  /// Ends with the first share that is complete: from then on the line is no
  /// longer full.
  @override
  Future<void> transfer(int connections, CancelToken stop) async {
    final share = (left / connections).ceil();
    await Future.any<void>([
      for (var i = 0; i < connections; i++)
        client.download(
          share,
          run.measurementId,
          onChunk: _onChunk,
          stop: stop,
        ),
    ]).timeout(limits.time - elapsed, onTimeout: () {});
    // Nothing came, or all of it at once, which can't be timed.
    if (throughput.time == Duration.zero) {
      throw const SpeedTestException('Too little arrived to measure.');
    }
  }

  void _onChunk(int bytes) {
    use(bytes);
    throughput.arrived(bytes, elapsed);
    if (meter.addBytes(bytes)) onLiveSpeed(meter.mbps);
  }
}
