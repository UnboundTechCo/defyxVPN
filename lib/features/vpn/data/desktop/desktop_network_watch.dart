import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:defyx_vpn/features/vpn/data/device_state.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Windows and Linux: tells the core when the device moves to another
/// network, so connections the move breaks don't count as cut. Only the kind
/// of link is passed. Android, iOS and macOS watch the network natively
/// (NetworkWatch).
class DesktopNetworkWatch {
  const DesktopNetworkWatch._();

  /// The tunnel's own address, which says nothing of the network under it.
  static const _tunnelAddress = '172.18.0.1';

  static Future<void> start() async {
    if (!(Platform.isWindows || Platform.isLinux)) return;
    try {
      // Fails where the system can't tell (Linux without NetworkManager).
      // Listening there would throw out of reach, so nothing is watched.
      await Connectivity().checkConnectivity();
    } catch (_) {
      return;
    }
    final states = Connectivity().onConnectivityChanged.handleError((_) {});
    moves(states).listen(VpnBridge().networkChanged);
  }

  /// The kind of link at each move to another, by the names of
  /// [DeviceState.link], or "none" when the device lost its network. The
  /// first state is where the device was, so no move, and a kind that isn't
  /// known says nothing.
  @visibleForTesting
  static Stream<String> moves(
    Stream<List<ConnectivityResult>> states, {
    Future<bool> Function() hasAddress = _hasAddress,
  }) async* {
    String? current;
    await for (final kinds in states) {
      var link = DeviceState.linkOf(kinds);
      // Windows also says "none" for a network that is up when it can't
      // reach Microsoft's test server, as in a shutdown.
      if (kinds.contains(ConnectivityResult.none) && !await hasAddress()) {
        link = 'none';
      }
      if (link == null || link == current) continue;
      if (current != null) yield link;
      current = link;
    }
  }

  static Future<bool> _hasAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      return interfaces
          .expand((interface) => interface.addresses)
          .any((address) => address.address != _tunnelAddress);
    } catch (_) {
      // Unknown, so nothing says the network is gone.
      return true;
    }
  }
}
