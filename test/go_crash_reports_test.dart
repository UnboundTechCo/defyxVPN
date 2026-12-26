// Go crash frames for reports, and the crash files an earlier run left.

import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_frames.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:flutter_test/flutter_test.dart';
// The parser the Crashlytics plugin uses for stack traces.
// ignore: depend_on_referenced_packages
import 'package:stack_trace/stack_trace.dart';
import 'package:defyx_vpn/core/telemetry/crash/previous_crash_reports.dart';

void main() {
  List<Frame> framesOf(GoTrace trace) =>
      Trace.parseVM(trace.stackTrace.toString()).frames;

  test('crash frames keep source locations and strip private paths', () {
    final stack = StackTrace.fromString(
      '#0      common.(*AppState).Stop (file:///home/somebody/build/core.go:19)\n'
      '#1      Vpn.connect (package:defyx_vpn/core/vpn.dart:51:6)\n'
      '#2      secret (https://192.0.2.1/token.go:9)\n'
      '#3      invalid (file:///build/somebody@example.com.go:5)',
    );

    expect(CrashFrame.fromStack(stack).map((frame) => frame.toJson()), [
      {'symbol': 'common.(*AppState).Stop', 'file': 'core.go', 'line': 19},
      {'symbol': 'Vpn.connect', 'file': 'vpn.dart', 'line': 51},
    ]);
    final sanitized = CrashFrame.sanitizedStack(stack).toString();
    expect(sanitized, isNot(contains('somebody')));
    expect(sanitized, isNot(contains('192.0.2.1')));
    expect(Trace.parseVM(sanitized).frames, hasLength(2));
  });

  test('text without a goroutine still has a summary', () {
    final trace = GoTrace.parse('fatal error: out of memory\n');
    expect(trace.summary, 'fatal error: out of memory');
    expect(framesOf(trace), isEmpty);
  });

  group('crash files left by an earlier run', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('crash_log_test'));
    tearDown(() async {
      await PreviousCrashReports.instance.start('');
      dir.deleteSync(recursive: true);
    });

    test('a pending report survives until consent is decided', () async {
      final file = File('${dir.path}/dxcore-crash.log')
        ..writeAsStringSync('panic: boom\n\ngoroutine 1 [running]:\n');
      await PreviousCrashReports.instance.start(dir.path);
      expect(file.existsSync(), isFalse);
      final pending = dir.listSync().whereType<File>().single;
      expect(pending.path, endsWith('.pending'));
      expect(pending.readAsStringSync(), startsWith('panic:'));
      await PreviousCrashReports.instance.poll();
      expect(pending.existsSync(), isTrue);
    });

    test('an explicit opt-out drops a pending report', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      File('${dir.path}/dxcore-crash.log').writeAsStringSync('panic: boom');
      await TelemetryConsent.set(false);
      await PreviousCrashReports.instance.start(dir.path);
      expect(dir.listSync().whereType<File>(), isEmpty);
      // The device keeps it for the user to read, never to send.
      final kept = await CrashLogArchive.instance.crashes();
      expect(kept.single.text, 'panic: boom');
    });

    test('nothing to report without a file or a directory', () async {
      await PreviousCrashReports.instance.start(dir.path);
      await PreviousCrashReports.instance.start('');
    });
  });
}
