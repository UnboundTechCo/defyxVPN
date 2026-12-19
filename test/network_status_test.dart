import 'package:defyx_vpn/features/vpn/data/network_status.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBridge implements VpnBridge {
  _FakeBridge({this.ping = '0', this.flag = 'xx', this.flagError});

  final String ping;
  final String flag;
  final Object? flagError;

  @override
  Future<String> getPing() async => ping;

  @override
  Future<String> getFlag() async {
    if (flagError != null) throw flagError!;
    return flag;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('the ping is formatted with grouping', () async {
    final status = NetworkStatus.withBridge(_FakeBridge(ping: '1234'));
    expect(await status.getPing(), '1,234');
  });

  test('a known country flag comes back in lower case', () async {
    final status = NetworkStatus.withBridge(_FakeBridge(flag: 'DE'));
    expect(await status.getFlag(), 'de');
  });

  test('an unknown country, or a failed lookup, is xx', () async {
    expect(
      await NetworkStatus.withBridge(_FakeBridge(flag: 'zz')).getFlag(),
      'xx',
    );
    expect(
      await NetworkStatus.withBridge(
        _FakeBridge(flagError: Exception('no flag')),
      ).getFlag(),
      'xx',
    );
  });

  test('the app shares one instance', () {
    expect(identical(NetworkStatus(), NetworkStatus()), isTrue);
  });
}
