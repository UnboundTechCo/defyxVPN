import 'dart:async';
import 'dart:io';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:defyx_vpn/core/platform/alert_sub.dart';

final class AudioService extends AlertSub {
  static bool _soundEnabledState = true;
  static const MethodChannel _vpnChannel = MethodChannel('com.defyx.vpn');

  // Created in init(), and only when the platform can play sound.
  AudioPlayer? _audioPlayer;

  @override
  Future<void> init() async {
    hasAction = _soundEnabledState;

    if (!await _canPlayAudio()) return;
    final player = _audioPlayer = AudioPlayer();

    try {
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setReleaseMode(ReleaseMode.stop);
    } catch (e) {
      AppLog.error('Error initializing audio player: $e');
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
      AppLog.error('Error checking audio support: $e');
      return false;
    }
  }

  @override
  void setActionEnabled(bool enabled) {
    hasAction = enabled;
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
                AppLog.error('Error playing sound on desktop: $e');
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
              AppLog.error('Error playing sound in post frame callback: $e');
            }
          });
        }
      }
    } catch (e) {
      AppLog.error('Error playing sound: $e');
    }
  }

  @override
  Future<void> success() async {
    try {
      await _playSound();
    } catch (e) {
      AppLog.error('Error in success audio: $e');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _audioPlayer?.stop();
    } catch (e) {
      AppLog.error('Error stopping sound: $e');
    }
  }

  @override
  Future<void> short() async {
    try {
      // await _playSound();
    } catch (e) {
      AppLog.error('Error in short audio: $e');
    }
  }

  @override
  Future<void> error() async {
    try {
      // await _playSound();
    } catch (e) {
      AppLog.error('Error in error audio: $e');
    }
  }

  @override
  Future<void> heartbeat() async {
    try {
      // await _playSound();
    } catch (e) {
      AppLog.error('Error in heartbeat audio: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _audioPlayer?.stop();
      await _audioPlayer?.dispose();
    } catch (e) {
      AppLog.error('Error disposing audio player: $e');
    }
  }
}
