import 'dart:io';

import 'package:defyx_vpn/shared/services/crash_frames.dart';
import 'package:defyx_vpn/shared/services/go_crash.dart';
import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:flutter_test/flutter_test.dart';
// The parser the Crashlytics plugin uses for stack traces.
// ignore: depend_on_referenced_packages
import 'package:stack_trace/stack_trace.dart';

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

  // What the core's crash file holds after a stack overflow: Go 1.27,
  // -trimpath, GOTRACEBACK=system (the fp/sp/pc of a Go library's crash
  // level), from a copy of the recursion in DXcore r6.4.5's ParseConfigs.
  // Go writes "fatal error: stack overflow" before it starts copying to the
  // file, so the file begins at "runtime stack:".
  test('a stack overflow is blamed on the call that recurses', () {
    final output = File('test/fixtures/go_stack_overflow.txt')
        .readAsStringSync();
    expect(output.trimLeft(), startsWith('runtime stack:'));

    final trace = GoTrace.parse(output);

    expect(trace.summary, 'fatal error in runtime.newstack: stack overflow');
    final frames = framesOf(trace);
    expect(frames, everyElement(isNot(isA<UnparsedFrame>())));
    expect(frames.map((f) => f.member), [
      'xray.ParseConfigs-range1',
      'strings.splitSeq.func1',
      'xray.ParseConfigs',
      'common.tryStep',
      'common.startVPN',
      'common.StartVPN.gowrap1',
      'runtime.goexit',
      'common.StartVPN',
    ]);
    expect(frames.first.line, 30);
    expect(
      frames.first.uri.path,
      'github.com/unboundtech/dxcore/DXcore/common/xray/shared.go',
    );
  });

  test('frames with fp, sp and pc are read', () {
    const output = '''
goroutine 57 gp=0x8f60b408 m=4 mp=0x8f080008 [running]:
runtime.throw({0xb2c4a1f0, 0xd})
	runtime/panic.go:1245 +0x48 fp=0x8fc5d6f0 sp=0x8fc5d6dc pc=0xb0a2a788
runtime.(*mcache).refill(0xa1b2c3d4, 0x12)
	runtime/mcache.go:207 +0x2bc fp=0x8fc5d718 sp=0x8fc5d6f0 pc=0xb09f1e2c
runtime.(*mcache).nextFree(0xa1b2c3d4, 0x12)
	runtime/malloc.go:1010 +0x80 fp=0x8fc5d740 sp=0x8fc5d718 pc=0xb09f5a10
runtime.mallocgc(0x10000, 0x0, 0x1)
	runtime/malloc.go:1150 +0x60 fp=0x8fc5d770 sp=0x8fc5d740 pc=0xb09f6b20
github.com/unboundtech/dxcore/DXcore/common.readBody(...)
	github.com/unboundtech/dxcore@v0.0.0-00010101000000-000000000000/DXcore/common/io.go:40
github.com/unboundtech/dxcore/DXcore/common.startVPN(0x8e1a2000)
	github.com/unboundtech/dxcore@v0.0.0-00010101000000-000000000000/DXcore/common/vpn.go:130 +0x5c fp=0x8fc5d7c0 sp=0x8fc5d770 pc=0xb2a01d3c
created by github.com/unboundtech/dxcore/DXcore/common.StartVPN in goroutine 31
	github.com/unboundtech/dxcore@v0.0.0-00010101000000-000000000000/DXcore/common/vpn.go:218 +0x15c
''';
    final trace = GoTrace.parse(output);

    expect(
      trace.summary,
      'fatal error in runtime.(*mcache).refill: out of memory',
    );
    final frames = framesOf(trace);
    expect(frames.map((f) => f.member), [
      'common.readBody',
      'common.startVPN',
      'common.StartVPN',
    ]);
    expect(frames.map((f) => f.line), [40, 130, 218]);
  });

  test('a fatal error without its line says where it was thrown', () {
    const output = '''
goroutine 25 gp=0x4000102a80 m=3 mp=0x4000100808 [running]:
internal/runtime/maps.fatal({0x1c2d3e4?, 0x0?})
	runtime/panic.go:1150 +0x20 fp=0x40001f1d40 sp=0x40001f1d20 pc=0x10044a3d0
runtime.mapassign_faststr(0x4000180000, 0x4000140060, {0x4000a1c000, 0x9})
	internal/runtime/maps/runtime_faststr.go:263 +0x3c fp=0x40001f1d90 sp=0x40001f1d40 pc=0x10040d12c
github.com/sagernet/sing-box/route.(*Router).cache(...)
	github.com/sagernet/sing-box@v1.12.0/route/router.go:88 +0x50 fp=0x40001f1dd0 sp=0x40001f1d90 pc=0x1009f0a50
''';
    final trace = GoTrace.parse(output);

    expect(
      trace.summary,
      'fatal error in runtime.mapassign_faststr: concurrent map access',
    );
    expect(framesOf(trace).single.member, 'route.(*Router).cache');
  });

  test('an unknown thrower is still named', () {
    const output = '''
runtime stack:
runtime.throw({0x1ad8ed0?, 0x2f19d296e008?})
	runtime/panic.go:1245 +0x48 fp=0x206992e28 sp=0x206992df8 pc=0x1abae68
runtime.(*gcWork).tryGet(0x4000037738)
	runtime/mgcwork.go:310 +0x30 fp=0x206992f58 sp=0x206992e28 pc=0x1aa071d
''';
    expect(
      GoTrace.parse(output).summary,
      'fatal error in runtime.(*gcWork).tryGet',
    );
  });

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
      final pending = dir.listSync().single as File;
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
      expect(dir.listSync(), isEmpty);
    });

    test('nothing to report without a file or a directory', () async {
      await PreviousCrashReports.instance.start(dir.path);
      await PreviousCrashReports.instance.start('');
    });
  });
}
