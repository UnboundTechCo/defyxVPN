import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/data/ad_countdown_store.dart';
import 'package:defyx_vpn/features/ads/domain/ad_countdown_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:flutter/foundation.dart';

/// Runs the ad countdown: one tick a second while the ad can be seen, a
/// request for the next AdMob ad before the end, then a rotation or the ad
/// box hidden. Reads and writes the ads state through [read] and [write].
class AdCountdownController {
  AdCountdownController({
    required AdsState Function() read,
    required void Function(AdsState) write,
    AdCountdownStore store = const AdCountdownStore(),
    DateTime Function() now = DateTime.now,
  }) : _read = read,
       _write = write,
       _store = store,
       _now = now;

  final AdsState Function() _read;
  final void Function(AdsState) _write;
  final AdCountdownStore _store;
  final DateTime Function() _now;
  Timer? _timer;

  /// Called when the ad's time is up and no rotation follows.
  VoidCallback? onAdShouldDispose;

  /// Called when the ad's time is up and the next one is ready.
  VoidCallback? onAdShouldRotate;

  /// Called to request the next AdMob ad shortly before rotation.
  VoidCallback? onAdShouldPreload;

  // The countdown only runs while the ad can be seen: AdMob counts on ads
  // staying up for their full time, and says not to rotate unseen ads.
  bool adOnScreen = true;
  bool appInForeground = true;

  // When the last ad (AdMob or in-house) appeared: caps the in-house ad for
  // a user back in the app (see AdStrategyManager.onAppReturned).
  DateTime? lastAdShownAt;

  /// Starts the countdown for a freshly shown ad at [seconds].
  void start(int seconds) {
    _timer?.cancel();
    lastAdShownAt = _now();

    // Update state immediately (synchronous)
    _write(_read().copyWith(countdown: seconds, showCountdown: true));

    // Clear old and save new start time in background (async)
    _store.clear().then((_) => _store.saveStart(_now()));

    _run();
  }

  /// Stops the countdown and hides it (called when the VPN disconnects).
  void stop() {
    _timer?.cancel();
    _write(
      _read().copyWith(showCountdown: false, countdown: countdownDuration),
    );
    _store.clear();
  }

  /// Stops the timer for good and clears the saved start.
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _store.clear();
  }

  void _run() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer timer) {
    if (!adOnScreen || !appInForeground) return; // Paused while unseen.

    final state = _read();
    if (state.countdown > 0) {
      final newCount = state.countdown - 1;
      AppLog.debug(
        '⏱️ Countdown: $newCount, rotation=${state.rotationCount}/$maxAdRotations',
      );
      _write(state.copyWith(countdown: newCount));

      // AdMob ad showing and another rotation to come: fetch the next one.
      if (shouldPreloadNextAd(newCount, _read())) onAdShouldPreload?.call();
      return;
    }

    AppLog.debug(
      '⏱️ Countdown finished - rotation=${state.rotationCount}/$maxAdRotations',
    );
    if (canRotateAd(state)) {
      AppLog.debug(
        '🔄 Rotating to next ad (${state.rotationCount + 1}/$maxAdRotations)',
      );
      // The rotation callback restarts the countdown with the new ad.
      onAdShouldRotate?.call();
      AppLog.debug('🔄 Ad rotation callback triggered');
      return;
    }

    AppLog.debug(
      '⏱️ Max rotations reached or no next ad - disposing and clearing state',
    );
    _write(withAdsHidden(state));
    onAdShouldDispose?.call();
    AppLog.debug('Ad disposal callback triggered');
    timer.cancel();
    _store.clear();
  }
}
