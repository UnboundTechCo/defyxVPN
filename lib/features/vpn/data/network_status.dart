import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/desktop_address.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class NetworkStatus implements NetworkProbePort {
  NetworkStatus._internal([VpnBridge? vpnBridge])
    : _vpnBridge = vpnBridge ?? VpnBridge();
  static final NetworkStatus _instance = NetworkStatus._internal();
  final VpnBridge _vpnBridge;
  factory NetworkStatus() {
    return _instance;
  }

  /// A separate instance over [vpnBridge] instead of the app's singleton.
  @visibleForTesting
  factory NetworkStatus.withBridge(VpnBridge vpnBridge) =>
      NetworkStatus._internal(vpnBridge);

  Future<String> getPing() async {
    final formatter = NumberFormat.decimalPattern();

    final ping = await _vpnBridge.getPing();

    final changePing = int.tryParse(ping);
    return formatter.format(changePing);
  }

  @override
  Future<String> getFlag() async {
    final List<String> allowedCountries = [
      'at',
      'au',
      'az',
      'be',
      'ca',
      'ch',
      'cz',
      'de',
      'dk',
      'ee',
      'es',
      'fi',
      'fr',
      'gb',
      'hr',
      'hu',
      'in',
      'ir',
      'it',
      'jp',
      'lv',
      'nl',
      'no',
      'pl',
      'pt',
      'ro',
      'rs',
      'se',
      'sg',
      'sk',
      'tr',
      'us',
      'ru',
      'xx',
    ];
    try {
      final flag = await _vpnBridge.getFlag();

      if (allowedCountries.contains(flag.toLowerCase())) {
        return flag.toLowerCase();
      }
      return 'xx';
    } catch (e) {
      return 'xx';
    }
  }

  @override
  Future<bool> checkConnectivity() => networkFound(
    Connectivity().checkConnectivity,
    hasAddress: DesktopAddress.counts ? DesktopAddress.found : null,
  );

  /// Whether [ask] names a link the VPN can connect over. Where it names
  /// none, or fails, [hasAddress] tells, on the systems that need it.
  @visibleForTesting
  static Future<bool> networkFound(
    Future<List<ConnectivityResult>> Function() ask, {
    Future<bool> Function()? hasAddress,
  }) async {
    try {
      if ((await ask()).any(_links.contains)) return true;
    } catch (_) {
      if (hasAddress == null) rethrow;
    }
    return await hasAddress?.call() ?? false;
  }

  static const _links = {
    ConnectivityResult.mobile,
    ConnectivityResult.wifi,
    ConnectivityResult.ethernet,
    ConnectivityResult.bluetooth,
  };

  // static Future<bool> checkConnectivity() async {
  //   try {
  //     final connectivityResult = await Connectivity().checkConnectivity();
  //     return connectivityResult.any((result) =>
  //     result == ConnectivityResult.mobile ||
  //         result == ConnectivityResult.wifi ||
  //         result == ConnectivityResult.ethernet ||
  //         result == ConnectivityResult.vpn);
  //   } catch (e) {
  //     // Fallback: try to resolve a DNS query
  //     try {
  //       final result = await dart_io.InternetAddress.lookup('google.com');
  //       return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  //     } catch (e) {
  //       return false;
  //     }
  //   }
  // }
}
