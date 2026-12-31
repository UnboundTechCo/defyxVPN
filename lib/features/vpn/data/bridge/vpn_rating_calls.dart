import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// The user's opinion of the connection in use, through the
/// `com.defyx.vpn` channel.
mixin VpnRatingCalls {
  @protected
  MethodChannel get vpnChannel;

  /// Tells the core whether the connection in use works well. The core keeps
  /// it on this device and chooses by it the next time. False when it wasn't
  /// taken: nothing is connected, or the core is too old for it.
  Future<bool> rateConnection({required bool good}) async {
    try {
      return (await vpnChannel.invokeMethod<bool>('rateConnection', {
            'good': '$good',
          })) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
