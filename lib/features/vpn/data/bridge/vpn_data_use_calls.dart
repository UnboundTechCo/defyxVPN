import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// Asks the VPN core how much its connections carried, through the
/// `com.defyx.vpn` channel.
mixin VpnDataUseCalls {
  @protected
  MethodChannel get vpnChannel;

  /// The core's runs this device still knows of, the one that is running
  /// last. Empty when the platform or its core doesn't count.
  Future<List<DataUse>> getDataUse() async {
    try {
      return DataUse.parse(
        await vpnChannel.invokeMethod<Object?>('getDataUse'),
      );
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }
}
