import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// The user's moves while connected (ConfigMove), through the
/// `com.defyx.vpn` channel.
mixin VpnMoveCalls {
  @protected
  MethodChannel get vpnChannel;

  /// Asks the core to start [move]; false when it can't: nothing is
  /// connected, or the core is too old for the move.
  Future<bool> move(ConfigMove move) async {
    try {
      return (await vpnChannel.invokeMethod<bool>(move.method)) ?? false;
    } catch (_) {
      return false;
    }
  }
}
