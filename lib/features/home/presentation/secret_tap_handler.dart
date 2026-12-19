import 'package:flutter/material.dart';
import 'package:defyx_vpn/core/platform/alert_service.dart';

/// Opens the app logs after seven quick taps on the hidden spot.
class SecretTapHandler {
  SecretTapHandler(this._showLogs, {AlertService? alertService})
    : alertService = alertService ?? AlertService();

  final void Function(BuildContext context) _showLogs;
  int _secretTapCounter = 0;
  DateTime? _lastTapTime;
  final AlertService alertService;

  void handleSecretTap(BuildContext context) {
    final now = DateTime.now();
    if (_lastTapTime != null && now.difference(_lastTapTime!).inSeconds > 3) {
      _secretTapCounter = 0;
    }
    _lastTapTime = now;
    _secretTapCounter++;

    if (_secretTapCounter >= 7) {
      alertService.heartbeat();
      _secretTapCounter = 0;
      _showLogs(context);
    }
  }

  void reset() {
    _secretTapCounter = 0;
    _lastTapTime = null;
  }
}
