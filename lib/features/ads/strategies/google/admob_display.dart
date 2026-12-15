import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Puts the ads of [AdMobSlots] on screen and takes them off: shows the
/// held ad, rotates to the next one, and hides.
class AdMobDisplay {
  AdMobDisplay(this._slots);

  final AdMobSlots _slots;

  bool isShowing(Ref ref) {
    final state = ref.read(adsProvider);
    return _slots.ad != null && state.nativeAdIsLoaded && state.showCountdown;
  }

  /// Rotation is for the ad shown after a disconnect, while the tunnel is
  /// still down (so requests carry the real IP).
  bool canRotate(Ref ref) =>
      _slots.shownNow &&
      _slots.onScreenAfterDisconnect &&
      ref.read(connectionStateProvider).status == ConnectionStatus.disconnected;

  /// The current ad's time is up and the next one is ready: cross-fade to
  /// it. Not after a connect tap: then the next ad is kept, unseen, for
  /// later, and the box empties.
  void rotate(Ref ref) {
    final next = _slots.nextAd;
    final nextLoadedAt = _slots.nextAdLoadedAt;
    _slots.nextAd = null;
    _slots.nextAdLoadedAt = null;
    final notifier = ref.read(adsProvider.notifier);
    notifier.setNextAdReady(false);

    if (next == null || !canRotate(ref)) {
      _slots.shownNow = false;
      _slots.onScreenAfterDisconnect = false;
      notifier.stopCountdownTimer();
      notifier.setAdLoaded(false);
      notifier.resetRotationCount();
      _slots.release();
      if (next != null) _slots.hold(next, nextLoadedAt);
      return;
    }

    AppLog.debug('Rotating to the next AdMob ad');
    _slots.nextFetchFailed = false;
    _slots.release(); // Disposed after the box's cross-fade.
    _slots.hold(next, nextLoadedAt);
    notifier.incrementRotationCount();
    notifier.setAdLoaded(true);
    notifier.startCountdownTimer(seconds: adMobDisplaySeconds);
  }

  /// The shown ad's time is up: removes it. False when no AdMob ad was
  /// shown: the countdown is shared, and an in-house ad's end must not
  /// drop the held AdMob ad.
  bool endShownAd() {
    if (!_slots.shownNow) return false;
    _slots.shownNow = false;
    _slots.onScreenAfterDisconnect = false;
    AppLog.debug('AdMob ad time is up');
    _slots.release();
    _slots.disposeNext();
    return true;
  }

  /// Shows the held ad, if a fresh one is ready: for the connection being
  /// made (the connect tap), or after a disconnect. Never requests one: at
  /// the tap the tunnel may come up any moment.
  void showHeld(Ref ref, {required bool forConnection}) {
    _slots.showAfterDisconnect = false;
    if (isShowing(ref)) return;
    final moment = forConnection ? 'connect tap' : 'after disconnect';
    if (!_slots.hasFreshUnseenAd) {
      AppLog.debug('No AdMob ad ready ($moment)');
      return;
    }
    AppLog.debug('Showing the held AdMob ad ($moment)');
    _slots.shownNow = true;
    _slots.onScreenAfterDisconnect = !forConnection;
    _slots.nextFetchFailed = false;
    _slots.disposeNext(); // A leftover from an earlier rotation, if any.
    if (forConnection) _slots.shownThisConnection = true;
    final notifier = ref.read(adsProvider.notifier);
    notifier.resetRotationCount();
    notifier.setAdLoaded(true);
    notifier.startCountdownTimer(seconds: adMobDisplaySeconds);
  }

  /// Hides a shown ad and frees it.
  void hide(Ref ref) {
    _slots.shownNow = false;
    _slots.onScreenAfterDisconnect = false;
    final notifier = ref.read(adsProvider.notifier);
    notifier.stopCountdownTimer();
    notifier.setAdLoaded(false);
    notifier.resetRotationCount();
    _slots.release();
    _slots.disposeNext();
  }
}
