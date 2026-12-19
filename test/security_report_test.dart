// The core's security report: its JSON, a map, and anything else; fields
// that aren't booleans read as not measured. The channel call answers
// "not measured" when the platform or its core can't tell.
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('com.defyx.vpn');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecurityReport.parse', () {
    test('reads the core JSON, nulls as not measured', () {
      expect(
        SecurityReport.parse(
          '{"dnsActive":true,"noDnsLeaks":null,'
          '"locationHidden":false,"ipHidden":true}',
        ),
        const SecurityReport(
          dnsActive: true,
          locationHidden: false,
          ipHidden: true,
        ),
      );
    });

    test('reads a map too', () {
      expect(
        SecurityReport.parse({'noDnsLeaks': true}),
        const SecurityReport(noDnsLeaks: true),
      );
    });

    test('anything else is not measured', () {
      for (final raw in [
        null,
        '',
        'not json',
        '[true]',
        42,
        {'dnsActive': 'yes', 'ipHidden': 1},
      ]) {
        expect(SecurityReport.parse(raw), SecurityReport.unmeasured);
      }
    });
  });

  test('complete once every check the core measures is answered', () {
    const measured = SecurityReport(
      dnsActive: true,
      locationHidden: false,
      ipHidden: true,
    );
    expect(measured.isComplete, isTrue);
    expect(SecurityReport.unmeasured.isComplete, isFalse);
    expect(
      const SecurityReport(dnsActive: true, ipHidden: true).isComplete,
      isFalse,
    );
  });

  group('getSecurityReport', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

    void answer(Future<Object?> Function(MethodCall call) handler) =>
        messenger.setMockMethodCallHandler(_channel, handler);

    test('asks the channel and reads its JSON', () async {
      String? method;
      answer((call) async {
        method = call.method;
        return '{"dnsActive":true,"ipHidden":false}';
      });
      expect(
        await VpnBridge().getSecurityReport(),
        const SecurityReport(dnsActive: true, ipHidden: false),
      );
      expect(method, 'getSecurityReport');
    });

    test('reads a map from the channel', () async {
      answer((_) async => {'locationHidden': true});
      expect(
        await VpnBridge().getSecurityReport(),
        const SecurityReport(locationHidden: true),
      );
    });

    test('a platform error is not measured', () async {
      answer((_) async => throw PlatformException(code: 'CORE'));
      expect(await VpnBridge().getSecurityReport(), SecurityReport.unmeasured);
    });

    test('a platform without the method is not measured', () async {
      expect(await VpnBridge().getSecurityReport(), SecurityReport.unmeasured);
    });
  });
}
