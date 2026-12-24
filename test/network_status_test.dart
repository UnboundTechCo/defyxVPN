import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_address.dart';
import 'package:defyx_vpn/features/vpn/data/network_status.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/services.dart';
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

  group('whether there is a network to connect over', () {
    Future<bool> found(List<ConnectivityResult>? kinds, {bool? address}) =>
        NetworkStatus.networkFound(
          () async => kinds ?? (throw Exception('no NetworkManager')),
          hasAddress: address == null ? null : () async => address,
        );

    test('a link the system names is one', () async {
      expect(await found([ConnectivityResult.wifi]), isTrue);
      expect(
        await found([ConnectivityResult.ethernet], address: false),
        isTrue,
      );
    });

    test('where it names none, on desktop an address tells', () async {
      for (final kinds in [
        [ConnectivityResult.none], // Windows, in a shutdown
        [ConnectivityResult.vpn], // Windows, over a dialled line
        [ConnectivityResult.other], // Linux, over a bridge
        null, // Linux without NetworkManager
      ]) {
        expect(await found(kinds, address: true), isTrue, reason: '$kinds');
        expect(await found(kinds, address: false), isFalse, reason: '$kinds');
      }
    });

    test('on a phone the system has the last word', () async {
      expect(await found([ConnectivityResult.none]), isFalse);
      expect(found(null), throwsException);
    });

    test('only desktop asks for the addresses', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => ['none']);
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        DesktopAddress.platformOverride = null;
      });
      DesktopAddress.platformOverride = false;
      expect(await NetworkStatus().checkConnectivity(), isFalse);
      DesktopAddress.platformOverride = true;
      expect(
        await NetworkStatus().checkConnectivity(),
        await DesktopAddress.found(),
      );
    });
  });
}
