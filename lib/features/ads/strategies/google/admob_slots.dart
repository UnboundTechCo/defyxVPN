import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The AdMob ads and flags that outlive one GoogleAdStrategy (it is
/// rebuilt when the ad environment changes): the held or shown ad, the
/// next one for a rotation, and where the one on screen came from.
class AdMobSlots {
  /// A load started under a consent that no longer holds was thrown away.
  static const consentChanged = 'CONSENT_CHANGED';

  // AdMob: show an ad within an hour of loading it.
  static const maxHeldAge = Duration(minutes: 50);

  // The held (or shown) ad.
  NativeAd? ad;
  DateTime? adLoadedAt;
  bool adSeen = false; // AdMob reported an impression

  // Whether the ad is on screen now, and whether one was shown since the
  // tunnel was last down (the manager shows an in-house ad when not).
  bool shownNow = false;
  bool shownThisConnection = false;

  // After a disconnect the next ad is shown as soon as it is ready, instead
  // of held for the connect tap.
  bool showAfterDisconnect = false;

  // The ad on screen was shown after a disconnect (it may rotate), not for
  // a connection.
  bool onScreenAfterDisconnect = false;

  // The next ad for a rotation, fetched shortly before the current one's
  // time is up.
  NativeAd? nextAd;
  DateTime? nextAdLoadedAt;

  // Fetching the next ad failed: the box closes when this one's time is up.
  bool nextFetchFailed = false;

  // Raised when the consent the ads were requested with no longer holds: a
  // load started before that is thrown away when it arrives.
  int consentEpoch = 0;

  bool get hasFreshUnseenAd {
    final loadedAt = adLoadedAt;
    return ad != null &&
        !adSeen &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < maxHeldAge;
  }

  void hold(NativeAd ad, DateTime? loadedAt) {
    this.ad = ad;
    adLoadedAt = loadedAt;
    adSeen = false;
  }

  /// [ad] becomes the next ad, replacing (and freeing) an earlier one.
  void holdNext(NativeAd ad) {
    disposeNext();
    nextAd = ad;
    nextAdLoadedAt = DateTime.now();
  }

  /// Drops the current ad; disposes it once the box has faded it out.
  void release() {
    final released = ad;
    ad = null;
    adLoadedAt = null;
    adSeen = false;
    if (released == null) return;
    Future.delayed(const Duration(milliseconds: 500), () {
      try {
        released.dispose();
      } catch (e) {
        AppLog.error('Error disposing NativeAd: $e');
      }
    });
  }

  void disposeNext() {
    final next = nextAd;
    nextAd = null;
    nextAdLoadedAt = null;
    try {
      next?.dispose();
    } catch (e) {
      AppLog.error('Error disposing NativeAd: $e');
    }
  }

  /// Tests: hold [held] as if it had just loaded.
  void debugHold(NativeAd? held) {
    ad = held;
    adLoadedAt = held == null ? null : DateTime.now();
    adSeen = false;
    shownNow = false;
    shownThisConnection = false;
    showAfterDisconnect = false;
    onScreenAfterDisconnect = false;
    nextFetchFailed = false;
  }

  /// Tests: [next] as the next ad for a rotation.
  void debugSetNext(NativeAd? next) {
    nextAd = next;
    nextAdLoadedAt = next == null ? null : DateTime.now();
  }
}
