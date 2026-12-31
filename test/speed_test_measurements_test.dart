import 'dart:io';

import 'package:defyx_vpn/features/speed_test/application/speed_test_measurements.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_speed_server.dart';

void main() {
  late FakeSpeedServer server;
  late SpeedTestRun run;
  late SpeedTestClient client;
  late List<SpeedTestState> states;

  setUpAll(() => HttpOverrides.global = null);

  setUp(() async {
    server = FakeSpeedServer();
    await server.start();
    run = SpeedTestRun();
    states = [const SpeedTestState()];
    client = await SpeedTestClient.create(
      cancelToken: run.cancelToken,
      routeThroughVpnProxy: false,
      baseUrl: server.baseUrl,
    );
  });

  tearDown(() async {
    client.close();
    await server.close();
  });

  Future<void> runAll() => SpeedTestMeasurements(
    run: run,
    client: client,
    liveUpdateClock: Stopwatch(),
    read: () => states.last,
    write: states.add,
  ).runAll();

  test('a whole run goes through its steps and stays in its limits', () async {
    await runAll();

    final steps = <SpeedTestStep>[];
    for (final state in states.skip(1)) {
      if (steps.isEmpty || steps.last != state.step) steps.add(state.step);
    }
    expect(steps, [
      SpeedTestStep.loading,
      SpeedTestStep.download,
      SpeedTestStep.upload,
    ]);
    final result = states.last.result;
    expect(result.downloadSpeed, greaterThan(0));
    expect(result.uploadSpeed, greaterThan(0));
    // The big number ends on the value of the result.
    expect(states.last.currentSpeed, result.uploadSpeed);

    int sum(List<int> values) => values.fold(0, (sum, value) => sum + value);
    expect(sum(server.downloads), 25000000);
    expect(sum(server.uploads), 12000000);
    expect(run.samples.transferredBytes, lessThanOrEqualTo(37000000));
  });

  test(
    'a run cancelled during the download never gets to the upload',
    () async {
      server.slow = true;
      final done = runAll();
      while (server.downloads.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      run.cancel();
      await done;

      expect(server.uploads, isEmpty);
      expect(states.last.step, SpeedTestStep.download);
      await server.idle();
    },
  );
}
