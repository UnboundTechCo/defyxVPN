import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
// The parser the Crashlytics plugin uses for stack traces.
// ignore: depend_on_referenced_packages
import 'package:stack_trace/stack_trace.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';
import 'package:defyx_vpn/core/telemetry/crash/core_crash_log.dart';
import 'package:defyx_vpn/core/telemetry/crash/tunnel_crash_log.dart';

void main() {
  List<Frame> framesOf(GoTrace trace) =>
      Trace.parseVM(trace.stackTrace.toString()).frames;

  test('an unrecovered panic starts at the caller of panic()', () {
    const output = '''
panic: runtime error: index out of range [3] with length 3

goroutine 42 [running]:
panic({0x10a2b40?, 0xc0001a2000?})
	/usr/local/go/src/runtime/panic.go:785 +0x132
github.com/unboundtech/dxcore/DXcore/common.(*AppState).pickConfig(0xc000100000, 0x3)
	/home/runner/work/DXcore/DXcore/common/vpn.go:412 +0x1c4
github.com/unboundtech/dxcore/DXcore/common.StartVPN({0xc0000a0000, 0x20}, ...)
	/home/runner/work/DXcore/DXcore/common/vpn.go:220 +0x88
created by github.com/unboundtech/dxcore/DXcore/common.connectLoop in goroutine 7
	/home/runner/work/DXcore/DXcore/common/loop.go:31 +0x40

goroutine 1 [chan receive]:
main.main()
	/x/main.go:9 +0x10
''';
    final trace = GoTrace.parse(output);

    expect(
      trace.summary,
      'panic: runtime error: index out of range [3] with length 3',
    );
    final frames = framesOf(trace);
    expect(frames, everyElement(isNot(isA<UnparsedFrame>())));
    expect(frames.map((f) => f.member), [
      'common.(*AppState).pickConfig',
      'common.StartVPN',
      'common.connectLoop',
    ]);
    expect(frames.first.line, 412);
    expect(
      frames.first.uri.path,
      '/home/runner/work/DXcore/DXcore/common/vpn.go',
    );
  });

  test('a fatal error skips the runtime frames', () {
    const output = '''
fatal error: concurrent map writes

goroutine 25 [running]:
internal/runtime/maps.fatal({0x1c2d3e4?, 0x0?})
	/usr/local/go/src/runtime/panic.go:1058 +0x20
runtime.mapassign_faststr(...)
	/usr/local/go/src/internal/runtime/maps/runtime_faststr.go:263 +0x3c
github.com/sagernet/sing-box/route.(*Router).cache(...)
	/go/pkg/mod/github.com/sagernet/sing-box@v1.12.0/route/router.go:88 +0x50
''';
    final trace = GoTrace.parse(output);

    expect(trace.summary, 'fatal error: concurrent map writes');
    final frames = framesOf(trace);
    expect(frames.single.member, 'route.(*Router).cache');
    expect(frames.single.line, 88);
  });

  test('a recovered panic from debug.Stack() starts past the recovery', () {
    const stack = '''
goroutine 18 [running]:
runtime/debug.Stack()
	/usr/local/go/src/runtime/debug/stack.go:26 +0x5e
github.com/unboundtech/dxcore/DXcore/common.SafeExec.func1()
	/home/runner/work/DXcore/DXcore/common/panic_handler.go:50 +0x45
panic({0x10a2b40?, 0x1d8e5c0?})
	/usr/local/go/src/runtime/panic.go:785 +0x132
github.com/unboundtech/dxcore/DXcore/common.MeasurePing()
	/home/runner/work/DXcore/DXcore/common/ping.go:17 +0x2a
''';
    final trace = GoTrace.parse(
      stack,
      fallbackSummary: 'Go panic in MeasurePing',
    );

    expect(trace.summary, 'Go panic in MeasurePing');
    expect(framesOf(trace).single.member, 'common.MeasurePing');
  });

  test('text without a goroutine still has a summary', () {
    final trace = GoTrace.parse('fatal error: out of memory\n');
    expect(trace.summary, 'fatal error: out of memory');
    expect(framesOf(trace), isEmpty);
  });

  group('crash files left by an earlier run', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('crash_log_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    // Crashlytics isn't set up in tests; reporting fails quietly, and the
    // file must still be gone so it is never reported twice.
    test('the core crash log is taken once', () async {
      final file = File('${dir.path}/${CoreCrashLog.fileName}')
        ..writeAsStringSync('panic: boom\n\ngoroutine 1 [running]:\n');
      await CoreCrashLog.reportPrevious(dir.path);
      expect(file.existsSync(), isFalse);
    });

    test('the tunnel exception log is taken once', () async {
      final file = File('${dir.path}/${TunnelCrashLog.fileName}')
        ..writeAsStringSync('NSInvalidArgumentException: bad\n0 Foo 0x1 bar');
      await TunnelCrashLog.reportPrevious(dir.path);
      expect(
        file.existsSync(),
        Platform.isIOS || Platform.isMacOS ? isFalse : isTrue,
      );
    });

    test('nothing to report without a file or a directory', () async {
      await CoreCrashLog.reportPrevious(dir.path);
      await CoreCrashLog.reportPrevious('');
    });
  });
}
