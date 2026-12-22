import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AnimationService {
  AnimationService._internal();
  static final AnimationService _instance = AnimationService._internal();
  factory AnimationService() => _instance;

  final Battery _battery = Battery();
  int _batteryLevel = 100;
  static const int _lowBatteryThreshold = 10;

  /// How long, at least, a placeholder shimmers on Windows before it rests.
  static const Duration windowsDecorationTime = Duration(seconds: 6);

  // Android: read on a background thread (MainActivity). battery_plus asks
  // over binder on the main thread, which can block for seconds (ANR).
  static const _androidBattery = MethodChannel('com.defyx.battery');

  Future<void>? _initialization;

  /// Starts following the battery level, once: each call used to add
  /// another listener.
  Future<void> init() => _initialization ??= _init();

  Future<void> _init() async {
    if (TvSupport.isTv) return; // No battery.
    try {
      // Android repeats the state with every battery broadcast; the level
      // is only read again when the state really changes.
      _battery.onBatteryStateChanged.distinct().listen((_) async {
        try {
          _batteryLevel = await _readLevel();
        } catch (_) {
          _batteryLevel = 100;
        }
      }, onError: (Object e) => AppLog.error('Battery state failed: $e'));
    } catch (e) {
      AppLog.error('Error initializing animation service: $e');
    }
  }

  Future<int> _readLevel() async {
    if (!Platform.isAndroid) return _battery.batteryLevel;
    final level = await _androidBattery.invokeMethod<int>('level');
    return (level == null || level < 0) ? 100 : level;
  }

  bool shouldAnimate() {
    return _batteryLevel > _lowBatteryThreshold;
  }

  Duration adjustDuration(Duration originalDuration) {
    return shouldAnimate() ? originalDuration : Duration.zero;
  }

  void conditionalRepeat(
    AnimationController controller, {
    bool reverse = false,
  }) {
    // A controller made on low battery got a zero duration from
    // adjustDuration. Repeating that divides by a zero period (NaN toInt)
    // once the battery is back up, so it stays still instead.
    final duration = controller.duration;
    if (shouldAnimate() && duration != null && duration > Duration.zero) {
      controller.repeat(reverse: reverse);
    } else {
      controller.stop();
    }
  }

  /// How many times a decoration taking [period] plays: 0, endlessly, but on
  /// Windows only enough to fill [windowsDecorationTime].
  ///
  /// Flutter redraws the whole window for each frame on Windows: a decoration
  /// that never stops costs a full frame many times a second for as long as
  /// it shows. For a placeholder that waits on nothing, such as the one in
  /// place of a ping that failed, that buys nothing.
  int decorationLoops(Duration period) =>
      defaultTargetPlatform == TargetPlatform.windows
      ? (windowsDecorationTime.inMicroseconds / period.inMicroseconds).ceil()
      : 0;

  void conditionalForward(AnimationController controller, {double? from}) {
    if (shouldAnimate()) {
      controller.forward(from: from);
    } else {
      controller.stop();
    }
  }
}
