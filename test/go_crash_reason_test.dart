// What a report says about why the core ended: enough to tell crashes apart,
// and nothing a library may have put into a panic.
import 'package:defyx_vpn/core/telemetry/crash/go_crash.dart';
import 'package:defyx_vpn/core/telemetry/crash/go_crash_reason.dart';
import 'package:flutter_test/flutter_test.dart';
// The parser the Crashlytics plugin uses for stack traces.
// ignore: depend_on_referenced_packages
import 'package:stack_trace/stack_trace.dart';

void main() {
  test("the Go runtime's own words are reported", () {
    for (final words in const [
      'fatal error: all goroutines are asleep - deadlock!',
      'fatal error: runtime: out of memory',
      'fatal error in runtime.newstack: stack overflow',
      'SIGSEGV: segmentation violation',
      'panic: runtime error: index out of range [3] with length 3',
      'panic: runtime error: slice bounds out of range [:8230] with capacity 8192',
      'panic: runtime error: integer divide by zero [recovered, repanicked]',
      'panic: interface conversion: interface {} is nil, not *tls.Conn',
      'panic: assignment to entry in nil map',
      'panic: close of closed channel',
    ]) {
      expect(reportedGoReason(words), words);
    }
  });

  test('the text of any other panic stays on the device', () {
    for (final text in const [
      'panic: dial tcp 192.0.2.7:443: connect: connection refused',
      'panic: vless://somebody@192.0.2.7:443?security=reality',
      'panic: close of 192.0.2.7:443',
      'panic: send on closed channel to example.com',
      'panic: main.Failure{Host:"example.com"}',
      'panic: ',
    ]) {
      expect(reportedGoReason(text), 'panic');
    }
    for (final text in const [
      '',
      'server=192.0.2.7',
      'SIGSEGV: segmentation violation\nhost=example.com',
    ]) {
      expect(reportedGoReason(text), 'no reason given');
    }
  });

  // Go 1.27's real output: runtime.fatal comes before the maps' own.
  test('a concurrent map write names the map access', () {
    const output = '''

goroutine 9 gp=0x1387b252780 m=3 mp=0x1387b215008 [running]:
runtime.fatal({0x104161809, 0x15})
	runtime/panic.go:1269 +0x74 fp=0x1387b213f20 sp=0x1387b213ee0 pc=0x10410ea94
internal/runtime/maps.fatal({0x104161809?, 0x0?})
	runtime/panic.go:1197 +0x18 fp=0x1387b213f40 sp=0x1387b213f20 pc=0x104143378
runtime.mapassign_fast64(0x104209310, 0x1387b1c2150, 0x0)
	internal/runtime/maps/runtime_fast64.go:192 +0x45 fp=0x1387b213fa8 sp=0x1387b213f40 pc=0x1040d60e5
main.main.func2()
	crashdemo/main.go:46 +0x58 fp=0x1387b213fe0 sp=0x1387b213fa8 pc=0x10415e118
''';
    expect(
      GoTrace.parse(output).summary,
      'fatal error in runtime.mapassign_fast64: concurrent map access',
    );
  });

  test('a signal on goroutine 0 is blamed on what the thread was running', () {
    const output = '''
SIGSEGV: segmentation violation
PC=0x7c65183114 m=3 sigcode=1 addr=0x0

goroutine 0 gp=0x40000061c0 m=3 mp=0x4000080008 [idle]:
runtime: g 0 gp=0x40000061c0: unknown pc 0x7c65183114
stack: frame={sp:0x7c60001000, fp:0x0} stack=[0x7c5ff00000,0x7c60002000)

goroutine 5 gp=0x4000003340 m=nil [chan receive]:
github.com/unboundtech/dxcore/DXcore/common.wait()
	github.com/unboundtech/dxcore/DXcore/common/wait.go:9 +0x20 fp=0x4000053fd0 sp=0x4000053f90 pc=0x7c64f0a3d0

goroutine 25 gp=0x4000102a80 m=3 mp=0x4000080008 [running, locked to thread]:
runtime.systemstack_switch()
	runtime/asm_arm64.s:240 +0x8 fp=0x40001f1d30 sp=0x40001f1d20 pc=0x7c64e8a108
github.com/unboundtech/dxcore/DXcore/common.startVPN(0x4000a1c000)
	github.com/unboundtech/dxcore/DXcore/common/vpn.go:130 +0x5c fp=0x40001f1dd0 sp=0x40001f1d30 pc=0x7c65001d3c
''';
    final trace = GoTrace.parse(output);
    expect(trace.summary, 'SIGSEGV: segmentation violation');
    final frame = Trace.parseVM(trace.stackTrace.toString()).frames.single;
    expect(frame.member, 'common.startVPN');
    expect(frame.line, 130);
  });
}
