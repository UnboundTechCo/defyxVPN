import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter/services.dart';

/// Asks the VPN core what it measured about the connection, through the
/// `com.defyx.vpn` channel.
mixin VpnSecurityCalls {
  @protected
  MethodChannel get vpnChannel;

  /// Every field unmeasured when the platform or its core can't tell.
  Future<SecurityReport> getSecurityReport() async {
    try {
      return SecurityReport.parse(
        await vpnChannel.invokeMethod<Object?>('getSecurityReport'),
      );
    } on MissingPluginException {
      return SecurityReport.unmeasured;
    } on PlatformException {
      return SecurityReport.unmeasured;
    }
  }
}
