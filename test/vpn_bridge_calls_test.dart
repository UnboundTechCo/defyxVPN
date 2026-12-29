import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('com.defyx.vpn');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  Object? Function(MethodCall call) answer = (_) => null;

  setUp(() {
    calls.clear();
    answer = (_) => null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return answer(call);
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('VpnBridge is one instance', () {
    expect(identical(VpnBridge(), VpnBridge()), isTrue);
  });

  test('each group sends its method names and arguments', () async {
    dotenv.loadFromString(envString: 'IS_TEST_MODE=true');
    final bridge = VpnBridge();
    await bridge.connectVpn(mode: 'm');
    await bridge.startVPN('f', 'p', true);
    await bridge.startTunnel(mode: 'm', rules: 'r', apps: 'a');
    await bridge.getFlowLine('t');
    await bridge.loginByCode('c', '{}');
    await bridge.getAppIcon('pkg');
    await bridge.networkChanged('wifi');
    await bridge.rateConnection(good: false);
    expect(calls.map((c) => [c.method, c.arguments]), [
      [
        'connect',
        {'mode': 'm'},
      ],
      [
        'startVPN',
        {'flowLine': 'f', 'pattern': 'p', 'deepScan': 'true'},
      ],
      [
        'startTunnel',
        {'mode': 'm', 'rules': 'r', 'apps': 'a'},
      ],
      [
        'getFlowLine',
        {'isTest': 'true', 'token': 't'},
      ],
      [
        'loginByCode',
        {'code': 'c', 'device': '{}'},
      ],
      [
        'getAppIcon',
        {'packageName': 'pkg'},
      ],
      [
        'networkChanged',
        {'link': 'wifi'},
      ],
      [
        'rateConnection',
        {'good': 'false'},
      ],
    ]);
  });

  test('null answers fall back to empty values', () async {
    final bridge = VpnBridge();
    expect(await bridge.isTunnelRunning(), isFalse);
    expect(await bridge.getCachedFlowLine(), '');
    expect(await bridge.getSharedDirectory(), '');
    expect(await bridge.isVPNPrepared(), isFalse);
  });

  // iOS and macOS until their tunnel takes ratings.
  test('a rating the platform does not know is not taken', () async {
    answer = (_) => throw MissingPluginException();
    expect(await VpnBridge().rateConnection(good: true), isFalse);
  });

  test('guarded calls swallow platform errors', () async {
    answer = (_) => throw PlatformException(code: 'x');
    final bridge = VpnBridge();
    expect(await bridge.getTunnelDns(), '');
    expect(await bridge.getPrivateDnsHost(), '');
    expect(await bridge.verifyGateway(), isFalse);
    expect(await bridge.getSigningCertificates(), isEmpty);
    expect(await bridge.getAppIcon('pkg'), isNull);
    await bridge.networkChanged('wifi');
    expect(await bridge.rateConnection(good: true), isFalse);
    expect(await bridge.getLastTunnelError(), isNull);
    expect(bridge.getPing(), throwsA(isA<PlatformException>()));
  });
}
