import 'dart:async';

import 'package:flutter/foundation.dart';

abstract class AlertSub {
  bool _hasAction = false;
  bool get hasAction => _hasAction;

  /// For the implementations: whether the action (vibration, sound) is on.
  @protected
  set hasAction(bool value) => _hasAction = value;

  Future<void> init();
  Future<void> success();
  Future<void> heartbeat();
  Future<void> error();
  Future<void> short();
  Future<void> cancel();
  void setActionEnabled(bool enabled);
}
