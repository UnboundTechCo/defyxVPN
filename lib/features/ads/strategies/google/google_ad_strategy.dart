import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/ad_loading_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/google/ad_retry_policy.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_display.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_loader.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_preflight.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_preloader.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob ads, shown from the moment the user taps connect:
/// - While the tunnel is down one ad is loaded and held, unseen, so the
///   request goes out with the real IP. The tap shows it; the impression
///   fires before the tunnel is up, so with the real IP too.
/// - It stays through connecting and connected for [adMobDisplaySeconds],
///   then hides. No requests after the tap: AdMob's traffic would leave
///   through the VPN, so no rotation then.
/// - Disconnecting removes it and shows another one, loaded then. That one
///   rotates while the user stays disconnected: the next ad is fetched
///   [adMobPreloadLeadSeconds] before its time is up and cross-faded in, up
///   to [maxAdRotations] times; the countdown pauses while the ad is out of
///   sight. A connect tap stops the rotation. When it ends, the next ad is
///   loaded and held for the tap.
///
/// Only where AdMob is on; see AdStrategyManager.
class GoogleAdStrategy implements AdLoadingStrategy {
  // The held, shown and next ads with their flags. Static, so they survive
  // a strategy rebuild.
  static final AdMobSlots _slots = AdMobSlots();
  static final AdMobLoader _loader = AdMobLoader(_slots);
  static final AdMobDisplay _display = AdMobDisplay(_slots);

  bool _hasInitialized = false;
  bool _disposed = false;
  AdsNotifier? _adsNotifier;
  final AdMobPreloader _preloader = AdMobPreloader(_slots, _loader, _display);

  final Color backgroundColor;
  final double cornerRadius;

  GoogleAdStrategy({required this.backgroundColor, required this.cornerRadius});

  @override
  String get strategyName => 'Google AdMob';

  /// Tests: hold [ad] as if it had just loaded.
  @visibleForTesting
  static void debugHoldAd(NativeAd? ad) => _slots.debugHold(ad);

  /// Tests: [ad] as the next ad for a rotation.
  @visibleForTesting
  static void debugSetNextAd(NativeAd? ad) => _slots.debugSetNext(ad);

  /// Whether an AdMob ad is on screen.
  bool get isShowingAd => _slots.shownNow && _slots.ad != null;

  /// Whether another AdMob ad will replace the one on screen when its time is
  /// up (the rotation after a disconnect), as far as known now.
  bool get nextAdExpected =>
      _slots.shownNow &&
      _slots.onScreenAfterDisconnect &&
      !_slots.nextFetchFailed;

  /// Whether an AdMob ad was shown for the current connection.
  bool get shownThisConnection => _slots.shownThisConnection;

  @override
  Future<void> initialize(Ref ref, {OnFallbackNeeded? onFallbackNeeded}) async {
    // (Only created on Android/iOS; see AdStrategyManager.)
    if (_hasInitialized) return;
    _hasInitialized = true;

    // The shown ad's countdown ends in here, or rotates to the next ad.
    final adsNotifier = ref.read(adsProvider.notifier);
    _adsNotifier = adsNotifier;
    // Once the shown ad's time is up, the next one is loaded if the tunnel
    // is down (otherwise that happens on disconnect).
    adsNotifier.setAdDisposalCallback(() {
      if (_display.endShownAd()) preload(ref);
    });
    adsNotifier.setAdPreloadCallback(() => _preloader.loadNextForRotation(ref));
    adsNotifier.setAdRotationCallback(() => _display.rotate(ref));
  }

  /// Makes sure an unseen ad is ready for the next connect tap. Requests
  /// only while the tunnel is down, so with the real IP.
  void preload(Ref ref) => _preloader.preload(ref);

  /// The consent the ads were requested with no longer holds (this launch's
  /// consent refresh withdrew it, or the user answered a form again): drop
  /// the shown, held and next ads, and throw away a load still on its way.
  /// Loading resumes once the consent allows it again (see App).
  void dropAds(Ref ref) {
    _slots.consentEpoch++;
    _preloader.retry.reset();
    AppLog.debug('AdMob ads dropped: the consent changed');
    if (_slots.shownNow) {
      _display.hide(ref);
    } else {
      _slots.release();
      _slots.disposeNext();
    }
  }

  /// Loads an ad and holds it (does not show it).
  @override
  Future<AdLoadResult> loadAd({required Ref ref}) =>
      _loader.load(ref, replaced: () => _disposed);

  @override
  Widget buildAdWidget({
    required BuildContext context,
    required AdsState state,
    required double cornerRadius,
  }) {
    final ad = _slots.ad;
    if (ad == null) return const SizedBox.shrink();
    try {
      return AdWidget(ad: ad);
    } catch (e) {
      AppLog.error('Error rendering AdWidget: $e');
      return const SizedBox.shrink();
    }
  }

  /// Whether a failed load is worth trying again; see [isRetryableAdLoad].
  @visibleForTesting
  static bool isRetryable(AdLoadResult result) => isRetryableAdLoad(result);

  @override
  void onConnectionStateChanged({
    required Ref ref,
    required ConnectionStatus previous,
    required ConnectionStatus current,
    required bool hasInitialized,
    required Function() onRefreshNeeded,
  }) {
    AppLog.debug(
      'GoogleAdStrategy connection: ${previous.name} -> ${current.name} '
      '(held: ${_slots.ad != null})',
    );

    // The connect tap.
    if (current == ConnectionStatus.loading &&
        (previous == ConnectionStatus.disconnected ||
            previous == ConnectionStatus.error ||
            previous == ConnectionStatus.noInternet)) {
      _preloader.retry.cancel();
      if (_display.isShowing(ref)) {
        // The ad from after the last disconnect is still up: it carries on
        // through this connection, and stops rotating.
        _slots.showAfterDisconnect = false;
        _slots.onScreenAfterDisconnect = false;
        _slots.shownThisConnection = true;
        return;
      }
      _display.showHeld(ref, forConnection: true);
      return;
    }

    if (adMobTunnelDown(current)) {
      _preloader.retry.reset();
      _slots.shownThisConnection = false;
      // The tunnel just went down (not a repeat of the same state): the ad
      // of that connection goes. After a disconnect - not a failed
      // connection, not the app starting - another ad shows, loaded now
      // with the real IP; otherwise it is held for the next tap.
      if (previous != current && !adMobTunnelDown(previous)) {
        if (_display.isShowing(ref)) _display.hide(ref);
        _slots.showAfterDisconnect =
            current == ConnectionStatus.disconnected &&
            (previous == ConnectionStatus.connected ||
                previous == ConnectionStatus.disconnecting);
      }
      preload(ref);
    }
  }

  @override
  bool shouldLoadNewAd(AdsState state) => !_slots.hasFreshUnseenAd;

  @override
  void dispose() {
    AppLog.debug('GoogleAdStrategy disposed');
    _disposed = true;
    _preloader.close();
    // They hold this instance's dead Ref; a replacement registers its own.
    _adsNotifier?.clearAdDisposalCallback();
    _adsNotifier?.clearAdPreloadCallback();
    _adsNotifier?.clearAdRotationCallback();
  }
}
