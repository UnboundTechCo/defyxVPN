import 'dart:async';
import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';

/// What the core can't see of the device when a connect starts (DXcore
/// 6.6.7): the kind of link it is on, so it remembers home Wi-Fi and mobile
/// data apart, and whether it saves power, so it checks the connection less
/// often. Anything that can't be read in time counts as unknown.
class DeviceState {
  const DeviceState._();

  // Android: read on a background thread (BatteryChannel.kt), not over
  // binder on the main thread.
  static const _androidBattery = MethodChannel('com.defyx.battery');
  static const _wait = Duration(seconds: 1);

  /// "wifi", "cellular", "ethernet", or null when unknown.
  static Future<String?> link() async {
    try {
      return linkOf(await Connectivity().checkConnectivity().timeout(_wait));
    } catch (_) {
      // Unknown: the core keys its memory by the network alone.
      return null;
    }
  }

  /// The one name of the links the device is on at once, as [link] gives it.
  /// NetworkWatch (Android, iOS, macOS) picks it in the same order.
  static String? linkOf(List<ConnectivityResult> kinds) {
    if (kinds.contains(ConnectivityResult.wifi)) return 'wifi';
    if (kinds.contains(ConnectivityResult.ethernet)) return 'ethernet';
    if (kinds.contains(ConnectivityResult.mobile)) return 'cellular';
    return null;
  }

  /// Whether battery saver (Android) or Low Power Mode (iOS) is on.
  static Future<bool> powerSaving() async {
    try {
      if (Platform.isAndroid) {
        final on = _androidBattery.invokeMethod<bool>('powerSaving');
        return await on.timeout(_wait) ?? false;
      }
      if (Platform.isIOS) {
        return await Battery().isInBatterySaveMode.timeout(_wait);
      }
    } catch (_) {
      // Unknown: the core checks the connection as usual.
    }
    return false;
  }
}
