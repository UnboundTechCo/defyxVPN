import 'dart:async';

import 'package:defyx_vpn/app/bootstrap/start_steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<StartStepsLate> reports;
  late StartSteps steps;

  setUp(() {
    reports = [];
    steps = StartSteps(report: (late) async => reports.add(late));
  });

  test('answers with what the step found', () async {
    expect(await steps.run('directory', () async => '/files'), '/files');
    await steps.reportLate();
    expect(reports, isEmpty);
  });

  testWidgets('goes on without a step that never answers', (tester) async {
    var done = false;
    String? found = 'not set';
    unawaited(
      steps.run('directory', () => Completer<String>().future).then((value) {
        found = value;
        done = true;
      }),
    );

    await tester.pump(const Duration(seconds: 4));
    expect(done, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(done, isTrue);
    expect(found, isNull);
  });

  testWidgets('a late step still takes effect, and is reported', (
    tester,
  ) async {
    final native = Completer<void>();
    var applied = false;
    unawaited(
      steps.run('telemetry', () async {
        await native.future;
        applied = true;
      }),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(applied, isFalse);

    native.complete();
    await tester.pump();
    expect(applied, isTrue);

    await steps.reportLate();
    expect(reports.single.steps, ['telemetry']);
    expect('${reports.single}', 'Late at start-up: telemetry');
  });

  testWidgets('a step that fails after its limit is left alone', (
    tester,
  ) async {
    final native = Completer<void>();
    unawaited(steps.run('telemetry', () => native.future));
    await tester.pump(const Duration(seconds: 5));
    native.completeError(StateError('too late'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  test('goes on without a step that fails, which is not late', () async {
    final found = await steps.run<String>(
      'directory',
      () async => throw StateError('no native side'),
    );
    expect(found, isNull);
    await steps.reportLate();
    expect(reports, isEmpty);
  });

  test('a step that throws at once does not stop the start', () async {
    expect(
      await steps.run<String>('directory', () => throw StateError('no')),
      isNull,
    );
  });
}
