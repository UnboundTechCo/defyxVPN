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
  Future<List<DataUse>> getDataUse() => _runs('getDataUse');

  /// The running one alone, as the core has it now; null when the platform or
  /// its core doesn't count, or the tunnel isn't up.
  Future<DataUse?> getLiveDataUse() async =>
      (await _runs('getLiveDataUse')).lastOrNull;

  Future<List<DataUse>> _runs(String method) async {
    try {
      return DataUse.parse(await vpnChannel.invokeMethod<Object?>(method));
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }
}
