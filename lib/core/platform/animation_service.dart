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

  /// How long, at least, a decoration moves on Windows before it rests.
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
  /// Flutter cannot repaint a part of the window on Windows: each frame draws
  /// all of it again, multisampled, and copies it to the screen. However
  /// small the decoration, an endless one kept the GPU near full load for as
  /// long as the page was open.
  int decorationLoops(Duration period) =>
      defaultTargetPlatform == TargetPlatform.windows
      ? (windowsDecorationTime.inMicroseconds / period.inMicroseconds).ceil()
      : 0;

  /// Moves a decoration (the pulse around the connect button, the arrow on
  /// in-house ads) back and forth for its [decorationLoops], after which it
  /// rests where it began.
  ///
  /// Call it again when there is something new to draw the eye to: a
  /// decoration that rests moves again, an endless one just goes on.
  void repeatDecoration(AnimationController controller) {
    final duration = controller.duration ?? Duration.zero;
    final loops = duration > Duration.zero ? decorationLoops(duration * 2) : 0;
    if (loops == 0) {
      if (!controller.isAnimating) conditionalRepeat(controller, reverse: true);
      return;
    }
    if (!shouldAnimate()) return;
    // The last tick lands a little after the end, or long after it when the
    // app was in the background meanwhile: back to where it began. Not run
    // when stopped or repeated anew before that.
    controller
        .repeat(reverse: true, count: 2 * loops)
        .then((_) => controller.value = controller.lowerBound);
  }

  void conditionalForward(AnimationController controller, {double? from}) {
    if (shouldAnimate()) {
      controller.forward(from: from);
    } else {
      controller.stop();
    }
  }
}
