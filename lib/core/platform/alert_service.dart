import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:defyx_vpn/core/platform/alert_sub.dart';
import 'package:defyx_vpn/core/platform/vibration_service.dart';
import 'package:defyx_vpn/core/platform/audio_service.dart';

class AlertService {
  AlertService._internal();
  static final AlertService _instance = AlertService._internal();
  factory AlertService() => _instance;

  AlertSub? _alertSub;
  final Battery _battery = Battery();
  int _batteryLevel = 100;

  bool get _canAlert => _batteryLevel > 20;

  Future<void>? _initialization;

  /// Sets up the alert backend once; later calls (App, VPN and the speed
  /// test each call it) wait for that. Each call used to make a new audio
  /// player, never disposed, and add another battery listener.
  Future<void> init() => _initialization ??= _init();

  Future<void> _init() async {
    if (kIsWeb ||
        (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      _alertSub = AudioService();
    } else if (Platform.isIOS || Platform.isAndroid) {
      _alertSub = VibrationService();
    }

    await _alertSub?.init();

    _battery.onBatteryStateChanged.listen((BatteryState state) async {
      await _battery.batteryLevel
          .then((value) => _batteryLevel = value)
          .catchError((error) => _batteryLevel = 100);
    });
  }

  void _runAlert(void Function()? fn) {
    if (_canAlert && _alertSub?.hasAction == true) fn?.call();
  }

  void success() => _runAlert(_alertSub?.success);
  void heartbeat() => _runAlert(_alertSub?.heartbeat);
  void error() => _runAlert(_alertSub?.error);
  void short() => _runAlert(_alertSub?.short);
  void cancel() => _runAlert(_alertSub?.cancel);
  void setActionEnabled(bool enabled) => _alertSub?.setActionEnabled(enabled);
}
