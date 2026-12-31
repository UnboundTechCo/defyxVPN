import 'dart:io';

import 'package:defyx_vpn/features/speed_test/application/services/download_measurement.dart';
import 'package:defyx_vpn/features/speed_test/application/services/upload_measurement.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';

import 'fake_speed_server.dart';

/// One direction of a speed test against a [FakeSpeedServer], with limits of
/// the test's choice.
class SpeedDirectionRig {
  late FakeSpeedServer server;
  late SpeedTestRun run;
  late SpeedTestClient _client;

  void setUpAll() => HttpOverrides.global = null;

  Future<void> setUp() async {
    server = FakeSpeedServer();
    await server.start();
    run = SpeedTestRun();
    _client = await SpeedTestClient.create(
      cancelToken: run.cancelToken,
      routeThroughVpnProxy: false,
      baseUrl: server.baseUrl,
    );
  }

  Future<void> tearDown() async {
    _client.close();
    await server.close();
  }

  DownloadMeasurement download({
    required int connections,
    required int bytes,
    Duration time = const Duration(seconds: 6),
  }) => DownloadMeasurement(
    client: _client,
    run: run,
    onLiveSpeed: (_) {},
    limits: DirectionLimits(connections: connections, bytes: bytes, time: time),
  );

  UploadMeasurement upload({
    required int connections,
    required int bytes,
    Duration time = const Duration(seconds: 6),
    Duration roundTrip = Duration.zero,
  }) => UploadMeasurement(
    client: _client,
    run: run,
    onLiveSpeed: (_) {},
    roundTrip: roundTrip,
    limits: DirectionLimits(connections: connections, bytes: bytes, time: time),
  );
}
