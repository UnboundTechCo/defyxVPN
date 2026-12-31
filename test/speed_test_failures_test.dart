// What a direction does when connections fail.
import 'package:defyx_vpn/features/speed_test/data/speed_test_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/speed_direction_rig.dart';

void main() {
  final rig = SpeedDirectionRig();

  setUpAll(rig.setUpAll);
  setUp(rig.setUp);
  tearDown(rig.tearDown);

  test('one that breaks ends the others, and the direction goes on', () async {
    rig.server
      ..slow = true
      ..breaks = 1;
    final mbps = await rig
        .download(
          connections: 4,
          bytes: 8000000,
          time: const Duration(milliseconds: 600),
        )
        .measure();

    // Four that ended early, then four with what was left of the limit.
    final asked = rig.server.downloads;
    expect(asked, hasLength(8));
    expect(asked.take(4), List.filled(4, 2000000));
    expect(asked.last, lessThan(2000000));
    expect(rig.run.samples.requestFailures, 1);
    expect(rig.run.samples.requestAttempts, 8);
    expect(mbps, greaterThan(0));
    await rig.server.idle();
  });

  test('three breaks in a row end the test', () async {
    rig.server
      ..slow = true
      ..breaks = 1000;
    await expectLater(
      rig.download(connections: 4, bytes: 8000000).measure(),
      throwsA(isA<SpeedTestException>()),
    );

    expect(rig.server.downloads, hasLength(12));
    await rig.server.idle();
  });

  test('what was measured before a break counts if it is enough', () async {
    rig.server
      ..slow = true
      ..breaks = 1
      ..breakAfter = const Duration(milliseconds: 1500);
    final mbps = await rig.download(connections: 4, bytes: 8000000).measure();

    expect(mbps, greaterThan(0));
    expect(rig.server.downloads, hasLength(4));
    expect(rig.run.samples.requestFailures, 1);
  });

  test('a connection that does not open is left out', () async {
    // In pieces over some time: a share that comes at once can't be timed.
    rig.server.slow = true;
    rig.server.failNext.add(500);
    await rig
        .download(
          connections: 4,
          bytes: 3000000,
          time: const Duration(seconds: 1),
        )
        .measure();

    expect(rig.server.downloads, List.filled(3, 1000000));
    expect(rig.run.samples.requestFailures, 1);
  });

  test('a cancelled run ends its requests at once', () async {
    rig.server.slow = true;
    final direction = rig.download(connections: 4, bytes: 8000000);
    final clock = Stopwatch()..start();
    final measured = direction.measure();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    rig.run.cancel();
    await measured;

    expect(clock.elapsed, lessThan(const Duration(seconds: 1)));
    expect(rig.server.downloads, hasLength(4));
    await rig.server.idle();
  });
}
