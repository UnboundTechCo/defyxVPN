import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_address.dart';
import 'package:defyx_vpn/features/vpn/data/device_state.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Windows and Linux: tells the core when the device moves to another
/// network, so connections the move breaks don't count as cut. Only the kind
/// of link is passed. Android, iOS and macOS watch the network natively
/// (NetworkWatch).
class DesktopNetworkWatch {
  const DesktopNetworkWatch._();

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
    Future<bool> Function() hasAddress = DesktopAddress.found,
  }) async* {
    String? current;
    await for (final kinds in states) {
      var link = DeviceState.linkOf(kinds);
      // Windows also says "none" for a network that is up (DesktopAddress).
      if (kinds.contains(ConnectivityResult.none) && !await hasAddress()) {
        link = 'none';
      }
      if (link == null || link == current) continue;
      if (current != null) yield link;
      current = link;
    }
  }
}
