// Windows and Linux: the core is told of each move to another network, and
// of nothing else.

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_network_watch.dart';
import 'package:flutter_test/flutter_test.dart';

const _wifi = ConnectivityResult.wifi;
const _ethernet = ConnectivityResult.ethernet;
const _mobile = ConnectivityResult.mobile;
const _none = ConnectivityResult.none;

Future<List<String>> _moves(
  List<List<ConnectivityResult>> states, {
  bool hasAddress = false,
}) => DesktopNetworkWatch.moves(
  Stream.fromIterable(states),
  hasAddress: () async => hasAddress,
).toList();

void main() {
  test('each move to another link is told once, by its kind', () async {
    expect(
      await _moves([
        [_wifi],
        [_ethernet],
        [_ethernet],
        [_mobile],
        [_none],
        [_wifi],
      ]),
      ['ethernet', 'cellular', 'none', 'wifi'],
    );
  });

  test('where the device was at the start is no move', () async {
    expect(
      await _moves([
        [_none],
      ]),
      isEmpty,
    );
    expect(
      await _moves([
        [_none],
        [_wifi],
      ]),
      ['wifi'],
    );
  });

  test('our own tunnel coming up is no move', () async {
    expect(
      await _moves([
        [_wifi],
        [_wifi, ConnectivityResult.vpn],
        [ConnectivityResult.other],
        [_wifi, ConnectivityResult.other],
      ]),
      isEmpty,
    );
  });

  test('"none" is no move while the device still has an address', () async {
    expect(
      await _moves([
        [_wifi],
        [_none],
        [_wifi],
      ], hasAddress: true),
      isEmpty,
    );
  });
}
