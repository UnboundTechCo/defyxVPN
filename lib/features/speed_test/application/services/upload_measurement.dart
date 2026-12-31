import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:defyx_vpn/features/speed_test/application/services/direction_measurement.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/data/transfer_sample.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:dio/dio.dart';

/// Measures how fast data gets out.
///
/// Only the server's answers count: what a socket or the VPN's local proxy
/// took over has not left the device yet.
class UploadMeasurement extends DirectionMeasurement {
  UploadMeasurement({
    required super.client,
    required super.run,
    required super.onLiveSpeed,
    required this.roundTrip,
    super.limits = SpeedMeasurementConfig.upload,
  }) : super(type: MeasurementType.upload);

  /// The part of an answer's time that has nothing to do with the speed.
  final Duration roundTrip;

  final Uint8List _payload = SpeedTestClient.createPayload(
    SpeedMeasurementConfig.largestUploadPiece,
  );

  /// The size of the pieces the other connections join in with, or 0 when
  /// the line is too slow for more of them.
  Completer<int> _joinWith = Completer();

  /// The last answer on each connection, for the live speed.
  Map<int, TransferSample> _latest = {};

  /// When the first connection had nothing left to send. The line isn't full
  /// from then on.
  Duration? _dry;

  @override
  double get speed => throughput.speed(until: _dry);

  @override
  Future<void> transfer(int connections, CancelToken stop) async {
    _joinWith = Completer();
    _latest = {};
    _dry = null;
    await Future.wait([
      for (var i = 0; i < connections; i++) _sendPieces(i, stop),
    ], eagerError: true);
  }

  Future<void> _sendPieces(int connection, CancelToken stop) async {
    var size = connection < SpeedMeasurementConfig.firstUploadConnections
        ? SpeedMeasurementConfig.firstUploadPiece
        : await _joinWith.future;
    if (size == 0) return;
    var took = Duration.zero;
    // A piece that would take as long as the last one has to end in time.
    while (left > 0 && elapsed + took < limits.time) {
      size = min(size, left);
      use(size);
      final answer = await client.upload(
        Uint8List.sublistView(_payload, 0, size),
        run.measurementId,
        stop: stop,
      );
      took = answer.duration;
      _count(connection, answer);
      if (took > SpeedMeasurementConfig.quickAnswer + roundTrip) continue;
      size = min(size * 2, SpeedMeasurementConfig.largestUploadPiece);
      if (!_joinWith.isCompleted) _joinWith.complete(size);
    }
    _dry ??= elapsed;
    if (!_joinWith.isCompleted) _joinWith.complete(0);
  }

  void _count(int connection, TransferSample answer) {
    final wait = min(
      roundTrip.inMicroseconds,
      (answer.duration * 0.8).inMicroseconds,
    );
    throughput.carried(
      answer.bytes,
      from: elapsed - answer.duration + Duration(microseconds: wait),
      to: elapsed,
    );
    _latest[connection] = answer;
    meter.addSample(_latest.values.fold(0, (sum, last) => sum + last.mbps));
    onLiveSpeed(meter.mbps);
  }
}
