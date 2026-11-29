import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

class AnimationService {
  AnimationService._internal();
  static final AnimationService _instance = AnimationService._internal();
  factory AnimationService() => _instance;

  final Battery _battery = Battery();
  int _batteryLevel = 100;
  static const int _lowBatteryThreshold = 10;

  Future<void> init() async {
    try {
      _battery.onBatteryStateChanged.listen((BatteryState state) async {
        await _battery.batteryLevel
            .then((value) => _batteryLevel = value)
            .catchError((error) => _batteryLevel = 100);
      });
    } catch (e) {
      debugPrint('Error initializing animation service: $e');
    }
  }

  bool shouldAnimate() {
    return _batteryLevel > _lowBatteryThreshold;
  }

  Duration adjustDuration(Duration originalDuration) {
    return shouldAnimate() ? originalDuration : Duration.zero;
  }

  void conditionalRepeat(AnimationController controller,
      {bool reverse = false}) {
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

  void conditionalForward(AnimationController controller, {double? from}) {
    if (shouldAnimate()) {
      controller.forward(from: from);
    } else {
      controller.stop();
    }
  }
}
