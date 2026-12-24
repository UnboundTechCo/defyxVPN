import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Whether a Windows or Linux device is on a network, by its own addresses.
/// The system's answer isn't enough there: Windows says there is no network
/// when it can't reach Microsoft's test server, as in a shutdown, and Linux
/// can't tell without NetworkManager.
class DesktopAddress {
  const DesktopAddress._();

  /// The tunnel's own address, which says nothing of the network under it.
  static const _tunnel = '172.18.0.1';

  @visibleForTesting
  static bool? platformOverride;

  /// Whether the addresses are asked on this system at all.
  static bool get counts =>
      platformOverride ?? (Platform.isWindows || Platform.isLinux);

  static Future<bool> found() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      return interfaces
          .expand((interface) => interface.addresses)
          .any((address) => address.address != _tunnel);
    } catch (_) {
      // Unknown, so nothing says the network is gone.
      return true;
    }
  }
}
