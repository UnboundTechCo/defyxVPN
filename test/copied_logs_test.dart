// What "Copy Logs" puts on the clipboard: the newest of the log and the
// newest crashes, within what a phone takes, and what was left out.
import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:defyx_vpn/features/logs/application/copied_logs.dart';
import 'package:flutter_test/flutter_test.dart';

String _title(CrashLogKind kind) => kind.fileName;

/// The crash at 10:[minute].
CrashLog _crash(int minute, String text) => (
  kind: CrashLogKind.core,
  at: DateTime(2026, 12, 26, 10, minute),
  text: text,
);

/// Whole lines of [length] characters in all, numbered from 0.
String _lines(int length) {
  final text = StringBuffer();
  for (var line = 0; text.length < length; line++) {
    text.writeln('line $line ${'x' * 80}');
  }
  return text.toString().substring(0, length);
}

void main() {
  test('a short log and its crashes are copied whole', () {
    expect(
      copiedLogsText(
        log: 'one\ntwo',
        crashes: [
          _crash(12, 'panic: boom\nmain.go:7'),
          _crash(11, 'panic: old'),
        ],
        title: _title,
      ),
      'one\ntwo\n\n'
      'core · 2026-12-26 10:12\npanic: boom\nmain.go:7\n\n'
      'core · 2026-12-26 10:11\npanic: old',
    );
  });

  test('nothing to copy is nothing', () {
    expect(copiedLogsText(title: _title), isEmpty);
  });

  test('of a long log its newest whole lines are copied', () {
    final log = [
      for (var i = 0; i < 5000; i++) 'line $i ${'x' * 90}',
    ].join('\n');
    final copied = copiedLogsText(log: log, title: _title);
    final [text, leftOut] = copied.split('\n\n');
    expect(text, startsWith('line '));
    expect(log, endsWith(text));
    expect(
      text.length,
      inInclusiveRange(copiedLogLength - 100, copiedLogLength),
    );
    final kilobytes = ((log.length - text.length) / 1024).ceil();
    expect(leftOut, '[Left out: $kilobytes KB of older lines]');
  });

  test('a log that just fits is copied whole', () {
    final log = _lines(copiedLogLength);
    expect(copiedLogsText(log: log, title: _title), log);
  });

  test('of a long crash its first whole lines are copied', () {
    final crash = 'panic: boom\n${_lines(256 * 1024 - 12)}';
    final copied = copiedLogsText(crashes: [_crash(12, crash)], title: _title);
    final [text, leftOut] = copied.split('\n\n');
    final [title, ...lines] = text.split('\n');
    expect(title, 'core · 2026-12-26 10:12');
    expect(lines.first, 'panic: boom');
    expect(lines.last, endsWith('x' * 80));
    expect(crash, startsWith(lines.join('\n')));
    expect(leftOut, '[Left out: 241 KB from the end of the crashes above]');
  });

  test('one line longer than the limit is cut within it', () {
    final crash = 'x' * (copiedCrashLength + 1);
    final log = 'y' * (copiedLogLength + 1);
    final copied = copiedLogsText(
      log: log,
      crashes: [_crash(12, crash)],
      title: _title,
    );
    expect('y'.allMatches(copied), hasLength(copiedLogLength));
    expect(copied, contains('\n${'x' * copiedCrashLength}\n'));
  });

  test('a full log with ten full crashes stays within the limit', () {
    final log = _lines(Log.maxLines * 90);
    final crashes = [
      for (var minute = 9; minute >= 0; minute--)
        _crash(minute, _lines(256 * 1024)),
    ];
    final copied = copiedLogsText(
      log: log,
      crashes: crashes,
      mostCrashes: crashesCopiedWithLog,
      title: _title,
    );
    expect(
      copied.length,
      lessThan(copiedLogLength + 3 * copiedCrashLength + 300),
    );
    expect('core · '.allMatches(copied), hasLength(3));
    expect(copied, contains('core · 2026-12-26 10:09'));
    expect(copied, isNot(contains('core · 2026-12-26 10:06')));
    expect(copied, endsWith(', older crashes: 7]'));
  });
}
