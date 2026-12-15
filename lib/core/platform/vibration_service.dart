import 'dart:async';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/core/platform/alert_sub.dart';

final class VibrationService extends AlertSub {
  static const MethodChannel _channel = MethodChannel('com.defyx.vibration');

  @override
  Future<void> init() async {
    try {
      hasAction = await _channel.invokeMethod<bool>('hasVibrator') ?? false;
    } catch (e) {
      AppLog.error('Error checking vibrator: $e');
      hasAction = false;
    }
  }

  @override
  void setActionEnabled(bool enabled) {
    hasAction = enabled;
  }

  Future<void> _vibrate(int duration) async {
    if (!hasAction) return;

    try {
      await _channel.invokeMethod('vibrate', {'duration': duration});
    } catch (e) {
      AppLog.error('Error in vibration: $e');
    }
  }

  @override
  Future<void> success() async {
    await _vibrate(75);
  }

  @override
  Future<void> heartbeat() async {
    await _vibrate(35);
  }

  @override
  Future<void> error() async {
    await _vibrate(100);
  }

  @override
  Future<void> short() async {
    await _vibrate(50);
  }

  @override
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod('cancel');
    } catch (e) {
      AppLog.error('Error canceling vibration: $e');
    }
  }
}
