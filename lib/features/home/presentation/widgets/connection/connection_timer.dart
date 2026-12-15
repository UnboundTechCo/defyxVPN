import 'dart:async';

import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_time_store.dart';
import 'package:flutter/foundation.dart';

/// [seconds] as `hh:mm:ss`.
String formatElapsed(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  return "${hours.toString().padLeft(2, '0')}:"
      "${minutes.toString().padLeft(2, '0')}:"
      "${secs.toString().padLeft(2, '0')}";
}

/// Counts the seconds the VPN has been connected, saving them every ten
/// seconds. Notifies listeners on each tick and on reset.
class ConnectionTimer extends ChangeNotifier {
  ConnectionTimer({ConnectionTimeStore store = const ConnectionTimeStore()})
    : _store = store;

  final ConnectionTimeStore _store;
  Timer? _timer;
  int _seconds = 0;
  String _formattedTime = "00:00:00";
  bool _disposed = false;

  int get seconds => _seconds;
  String get formattedTime => _formattedTime;
  bool get isRunning => _timer != null && _timer!.isActive;

  /// Picks up the time saved by an earlier run.
  Future<void> load() async {
    try {
      final saved = await _store.load();
      if (saved != null) {
        _seconds = saved;
        _updateFormattedTime();
      }
    } catch (e) {
      debugPrint('Error loading connection time: $e');
    }
  }

  Future<void> _save({bool isConnected = true}) async {
    try {
      await _store.save(_seconds, isConnected: isConnected);
    } catch (e) {
      debugPrint('Error saving connection time: $e');
    }
  }

  void start() {
    _timer?.cancel();
    _updateFormattedTime();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) return;

      _seconds++;
      _updateFormattedTime();
      notifyListeners();

      // Save less frequently to reduce I/O operations
      if (_seconds % 10 == 0) {
        _save();
      }
    });

    _save();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _save(isConnected: false);
  }

  Future<void> reset() async {
    _timer?.cancel();
    _timer = null;

    try {
      await _store.clear();
      if (_disposed) return;
      _seconds = 0;
      _updateFormattedTime();
      notifyListeners();
    } catch (e) {
      debugPrint('Error resetting timer: $e');
    }
  }

  void _updateFormattedTime() {
    _formattedTime = formatElapsed(_seconds);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
