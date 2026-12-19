import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:audioplayers/audioplayers.dart';

abstract class AlertSub {
  bool _hasAction = false;
  bool get hasAction => _hasAction;
  Future<void> init();
  Future<void> success();
  Future<void> heartbeat();
  Future<void> error();
  Future<void> short();
  Future<void> cancel();
  void setActionEnabled(bool enabled);
}

final class VibrationService extends AlertSub {
  static const MethodChannel _channel = MethodChannel('com.defyx.vibration');

  @override
  Future<void> init() async {
    try {
      _hasAction = await _channel.invokeMethod<bool>('hasVibrator') ?? false;
    } catch (e) {
      debugPrint('Error checking vibrator: $e');
      _hasAction = false;
    }
  }

  @override
  void setActionEnabled(bool enabled) {
    _hasAction = enabled;
  }

  Future<void> _vibrate(int duration) async {
    if (!_hasAction) return;

    try {
      await _channel.invokeMethod('vibrate', {'duration': duration});
    } catch (e) {
      debugPrint('Error in vibration: $e');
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
      debugPrint('Error canceling vibration: $e');
    }
  }
}

final class AudioService extends AlertSub {
  static bool _soundEnabledState = true;
  static const MethodChannel _vpnChannel = MethodChannel('com.defyx.vpn');

  // Created in init(), and only when the platform can play sound.
  AudioPlayer? _audioPlayer;

  @override
  Future<void> init() async {
    _hasAction = _soundEnabledState;

    if (!await _canPlayAudio()) return;
    final player = _audioPlayer = AudioPlayer();

    try {
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      debugPrint('Error initializing audio player: $e');
    }
  }

  /// On Linux, audioplayers aborts the whole app (in native code, so it can't
  /// be caught here) when GStreamer can't make a player, e.g. when no
  /// GStreamer plugins are found. The runner checks that first.
  static Future<bool> _canPlayAudio() async {
    if (kIsWeb || !Platform.isLinux) return true;
    try {
      return await _vpnChannel.invokeMethod<bool>('canPlayAudio') ?? false;
    } catch (e) {
      debugPrint('Error checking audio support: $e');
      return false;
    }
  }

  @override
  void setActionEnabled(bool enabled) {
    _hasAction = enabled;
    _soundEnabledState = enabled;
  }

  Future<void> _playSound() async {
    final player = _audioPlayer;
    if (!hasAction || player == null) return;

    try {
      if (!kIsWeb &&
          (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
        unawaited(
          player
              .stop()
              .then((_) {
                return player.play(AssetSource('sounds/notification.wav'));
              })
              .catchError((e) {
                debugPrint('Error playing sound on desktop: $e');
              }),
        );
      } else {
        if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
          await player.stop();
          await player.play(AssetSource('sounds/notification.wav'));
        } else {
          SchedulerBinding.instance.addPostFrameCallback((_) async {
            try {
              await player.stop();
              await player.play(AssetSource('sounds/notification.wav'));
            } catch (e) {
              debugPrint('Error playing sound in post frame callback: $e');
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  @override
  Future<void> success() async {
    try {
      await _playSound();
    } catch (e) {
      debugPrint('Error in success audio: $e');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _audioPlayer?.stop();
    } catch (e) {
      debugPrint('Error stopping sound: $e');
    }
  }

  @override
  Future<void> short() async {
    try {
      // await _playSound();
    } catch (e) {
      debugPrint('Error in short audio: $e');
    }
  }

  @override
  Future<void> error() async {
    try {
      // await _playSound();
    } catch (e) {
      debugPrint('Error in error audio: $e');
    }
  }

  @override
  Future<void> heartbeat() async {
    try {
      // await _playSound();
    } catch (e) {
      debugPrint('Error in heartbeat audio: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _audioPlayer?.stop();
      await _audioPlayer?.dispose();
    } catch (e) {
      debugPrint('Error disposing audio player: $e');
    }
  }
}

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
