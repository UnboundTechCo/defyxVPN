// The limits of a direction: its data, its time, and what a line that answers
// slowly gets.
import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/speed_direction_rig.dart';

int _sum(List<int> values) => values.fold(0, (sum, value) => sum + value);

void main() {
  final rig = SpeedDirectionRig();

  setUpAll(rig.setUpAll);
  setUp(rig.setUp);
  tearDown(rig.tearDown);

  test('a test uses little: the owner chose these limits', () {
    const down = SpeedMeasurementConfig.download;
    const up = SpeedMeasurementConfig.upload;
    expect(down.bytes, 25000000);
    expect(up.bytes, 12000000);
    expect(down.time, const Duration(seconds: 6));
    expect(up.time, const Duration(seconds: 6));
  });

  test('downloads share the data limit and ask for no more', () async {
    // In pieces over some time: a share that comes at once can't be timed.
    rig.server.slow = true;
    final mbps = await rig.download(connections: 4, bytes: 80000).measure();

    expect(rig.server.downloads, List.filled(4, 20000));
    expect(rig.run.samples.transferredBytes, lessThanOrEqualTo(80000));
    expect(mbps, greaterThan(0));
    await rig.server.idle();
  });

  test('a download ends when its time is up, and so do its requests', () async {
    rig.server.slow = true;
    final clock = Stopwatch()..start();
    final mbps = await rig
        .download(
          connections: 4,
          bytes: 25000000,
          time: const Duration(milliseconds: 400),
        )
        .measure();

    expect(clock.elapsed, lessThan(const Duration(seconds: 2)));
    expect(mbps, greaterThan(0));
    expect(rig.run.samples.requestFailures, 0);
    await rig.server.idle();
  });

  test('uploads stop at the data limit, in pieces that grow', () async {
    await rig.upload(connections: 12, bytes: 3000000).measure();

    final pieces = rig.server.uploads;
    expect(_sum(pieces), 3000000);
    expect(rig.run.samples.transferredBytes, 3000000);
    expect(pieces.where((size) => size == 50000), hasLength(4));
    expect(pieces, contains(100000));
    expect(pieces, contains(200000));
  });

  test('no piece is larger than the largest', () async {
    await rig.upload(connections: 1, bytes: 6000000).measure();

    expect(rig.server.uploads.take(6), [
      50000,
      100000,
      200000,
      400000,
      800000,
      1000000,
    ]);
    expect(_sum(rig.server.uploads), 6000000);
  });

  test('no piece starts that would end after the time', () async {
    rig.server.uploadAnswerDelay = const Duration(milliseconds: 300);
    await rig
        .upload(
          connections: 1,
          bytes: 12000000,
          time: const Duration(seconds: 1),
        )
        .measure();

    // At 0, 300 and 600 ms; the next would end at 1200. A busy computer
    // manages two.
    expect(rig.server.uploads.length, inInclusiveRange(2, 3));
  });

  test('a line that answers slowly gets no more connections', () async {
    rig.server.uploadAnswerDelay =
        SpeedMeasurementConfig.quickAnswer + const Duration(milliseconds: 100);
    final mbps = await rig
        .upload(
          connections: 12,
          bytes: 12000000,
          time: const Duration(milliseconds: 1200),
        )
        .measure();

    expect(rig.server.uploads, List.filled(4, 50000));
    expect(mbps, greaterThan(0));
  });

  test('a long round trip is not a slow answer', () async {
    rig.server.uploadAnswerDelay =
        SpeedMeasurementConfig.quickAnswer + const Duration(milliseconds: 100);
    await rig
        .upload(
          connections: 5,
          bytes: 12000000,
          time: const Duration(seconds: 3),
          roundTrip: const Duration(milliseconds: 500),
        )
        .measure();

    expect(rig.server.uploads.take(4), List.filled(4, 50000));
    expect(rig.server.uploads.skip(4), List.filled(5, 100000));
  });
}
