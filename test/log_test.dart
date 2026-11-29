import 'package:defyx_vpn/modules/core/log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final log = Log();
  setUp(log.clearLogs);

  test('a reader gets only the lines added since its last look', () {
    final start = log.position;
    log.addLog('one');
    log.addLog('two');

    final first = log.linesSince(start);
    expect(first.lines, ['one', 'two']);

    log.addLog('three');
    final next = log.linesSince(first.position);
    expect(next.lines, ['three']);
    expect(log.linesSince(next.position).lines, isEmpty);
  });

  test('multi-line messages become lines; empty ones are dropped', () {
    final start = log.position;
    log.addLog('panic: boom\n\ngoroutine 1 [running]:\n');
    expect(log.linesSince(start).lines, [
      'panic: boom',
      'goroutine 1 [running]:',
    ]);
  });

  test('keeps the newest lines only', () {
    for (var i = 0; i < Log.maxLines + 10; i++) {
      log.addLog('line $i');
    }
    final all = log.linesSince(0).lines;
    expect(all.length, Log.maxLines);
    expect(all.first, 'line 10');
    expect(all.last, 'line ${Log.maxLines + 9}');
    expect(log.getLogs().split('\n').length, Log.maxLines);
  });

  test('a reader behind the trimmed lines resumes at the oldest kept', () {
    final start = log.position;
    for (var i = 0; i < Log.maxLines + 3; i++) {
      log.addLog('line $i');
    }
    expect(log.linesSince(start).lines.first, 'line 3');
  });

  test('clearing keeps positions moving forward', () {
    log.addLog('before');
    final seen = log.position;
    log.clearLogs();
    log.addLog('after');
    expect(log.linesSince(seen).lines, ['after']);
  });
}
