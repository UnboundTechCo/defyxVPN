/// The ad box state and its countdown, shared by the AdMob and in-house
/// strategies (see [AdsState] for which flag belongs to which).
library;

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ad_countdown_controller.dart';
import 'package:defyx_vpn/features/ads/data/ad_countdown_store.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State notifier for managing ad state and countdown timer
class AdsNotifier extends Notifier<AdsState> {
  AdsNotifier({AdCountdownStore store = const AdCountdownStore()})
    : _store = store;

  @override
  AdsState build() {
    _countdown = AdCountdownController(
      read: () => state,
      write: (next) => state = next,
      store: _store,
    );
    _store.clearLeftover();
    ref.onDispose(_dispose);
    return const AdsState();
  }

  final AdCountdownStore _store;
  late final AdCountdownController _countdown;

  DateTime? get lastAdShownAt => _countdown.lastAdShownAt;
  @visibleForTesting
  set debugLastAdShownAt(DateTime? at) => _countdown.lastAdShownAt = at;

  /// Whether the ad box is on screen (false while another page covers it or
  /// the main screen is gone). Pauses the countdown when false.
  void setAdOnScreen(bool onScreen) => _countdown.adOnScreen = onScreen;

  /// Whether the app is in the foreground. Pauses the countdown when false.
  void setAppInForeground(bool foreground) =>
      _countdown.appInForeground = foreground;

  /// Start the countdown for a freshly shown ad: [countdownDuration] for
  /// in-house ads, [adMobDisplaySeconds] for AdMob.
  void startCountdownTimer({int seconds = countdownDuration}) =>
      _countdown.start(seconds);

  /// Stop the countdown timer and clear persisted state
  /// Called when VPN disconnects
  void stopCountdownTimer() => _countdown.stop();

  /// Mark that next ad is ready for rotation (pre-loaded)
  void setNextAdReady(bool ready) {
    AppLog.debug('Next ad ready: $ready');
    state = state.copyWith(nextAdReady: ready);
  }

  /// Increment rotation count and update timestamp
  void incrementRotationCount() {
    final newCount = state.rotationCount + 1;
    AppLog.debug(
      'Incrementing rotation count: ${state.rotationCount} -> $newCount',
    );
    state = state.copyWith(
      rotationCount: newCount,
      lastRotationAt: DateTime.now(),
    );
  }

  /// Reset rotation count (called when connection state changes)
  void resetRotationCount() {
    AppLog.debug('Resetting rotation count to 0');
    state = state.copyWith(
      rotationCount: 0,
      nextAdReady: false,
      lastRotationAt: null,
    );
  }

  /// Set ad as loaded (for Google AdMob ads)
  void setAdLoaded(bool isLoaded) {
    AppLog.debug('Ad loaded: $isLoaded');
    state = state.copyWith(
      nativeAdIsLoaded: isLoaded,
      adLoadFailed: false,
      adLoadedAt: isLoaded ? DateTime.now() : null,
    );
  }

  /// Set custom ad data (for internal/custom ads ONLY)
  ///
  /// OWNERSHIP: This method is EXCLUSIVELY for InternalAdStrategy.
  /// GoogleAdStrategy must NOT call this method.
  ///
  /// NOTE: This does NOT set nativeAdIsLoaded flag. That flag belongs to GoogleAdStrategy.
  void setCustomAdData(String imageUrl, String clickUrl) {
    AppLog.debug('Custom ad loaded: $imageUrl');
    state = state.copyWith(
      customImageUrl: imageUrl,
      customClickUrl: clickUrl,
      // NOTE: nativeAdIsLoaded is NOT set here - it belongs ONLY to GoogleAdStrategy
      adLoadFailed: false,
      adLoadedAt: DateTime.now(),
      customImageLoadFailed: false,
    );
  }

  /// Mark custom image load as failed
  void setCustomImageLoadFailed() {
    AppLog.error('Custom ad image failed to load');
    state = state.copyWith(customImageLoadFailed: true, adLoadFailed: true);
  }

  /// Clear internal/custom ad data (for switching to AdMob ads)
  void clearCustomAdData() {
    AppLog.debug('Clearing internal ad data');
    state = state.copyWith(
      customImageUrl: '',
      customClickUrl: '',
      customImageLoadFailed: false,
      nativeAdIsLoaded:
          false, // Clear this flag to prevent showing empty ad container
    );
  }

  /// Register a callback to be notified when ads should be disposed
  /// This allows strategies to clean up their ad instances (e.g., dispose NativeAd)
  void setAdDisposalCallback(VoidCallback callback) {
    AppLog.debug('Registered ad disposal callback');
    _countdown.onAdShouldDispose = callback;
  }

  /// Register a callback to be notified when ad should rotate to next
  /// This allows strategies to swap to pre-loaded ad (carousel pattern)
  void setAdRotationCallback(VoidCallback callback) {
    AppLog.debug('Registered ad rotation callback');
    _countdown.onAdShouldRotate = callback;
  }

  /// Register a callback to request the next AdMob ad before rotation.
  void setAdPreloadCallback(VoidCallback callback) =>
      _countdown.onAdShouldPreload = callback;

  /// Unregister the ad preload callback
  void clearAdPreloadCallback() => _countdown.onAdShouldPreload = null;

  /// Unregister the ad disposal callback
  void clearAdDisposalCallback() {
    AppLog.debug('Cleared ad disposal callback');
    _countdown.onAdShouldDispose = null;
  }

  /// Unregister the ad rotation callback
  void clearAdRotationCallback() {
    AppLog.debug('Cleared ad rotation callback');
    _countdown.onAdShouldRotate = null;
  }

  /// Set fallback status to internal ads
  void setFallenBackToInternal(bool hasFallenBack) {
    AppLog.debug('Fallen back to internal ads: $hasFallenBack');
    state = state.copyWith(hasFallenBackToInternal: hasFallenBack);
  }

  /// Set ad loading as failed with error details
  void setAdLoadFailed({
    String? errorCode,
    String? errorMessage,
    int? retryCount,
  }) {
    state = state.copyWith(
      adLoadFailed: true,
      nativeAdIsLoaded: false,
      lastErrorCode: errorCode,
      lastErrorMessage: errorMessage,
      retryCount: retryCount ?? state.retryCount,
    );
  }

  /// Reset state to initial values
  void resetState() async {
    state = const AdsState();
    await _store.clear();
  }

  void _dispose() {
    AppLog.debug('AdsNotifier disposing - stopping countdown timer');
    // Clear disposal callback
    _countdown.onAdShouldDispose = null;
    // Clear persisted countdown on dispose to prevent zombie timers
    _countdown.dispose();
  }
}

/// Provider for ads state management
final adsProvider = NotifierProvider<AdsNotifier, AdsState>(AdsNotifier.new);
