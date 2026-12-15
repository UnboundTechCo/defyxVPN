import 'package:defyx_vpn/features/ads/domain/ads_state.dart';

/// Whether the countdown, now at [count], should request the next AdMob
/// ad: an AdMob ad is showing, another rotation is to come, and none is
/// ready yet.
bool shouldPreloadNextAd(int count, AdsState state) =>
    count == adMobPreloadLeadSeconds &&
    state.nativeAdIsLoaded &&
    state.rotationCount < maxAdRotations &&
    !state.nextAdReady;

/// Whether a finished countdown rotates to the preloaded ad.
bool canRotateAd(AdsState state) =>
    state.rotationCount < maxAdRotations && state.nextAdReady;

/// [state] with every ad flag cleared, so the ad box hides, and the
/// rotation count reset for the next connection.
AdsState withAdsHidden(AdsState state) => state.copyWith(
  showCountdown: false,
  nativeAdIsLoaded: false,
  customImageUrl: '',
  customClickUrl: '',
  rotationCount: 0,
  nextAdReady: false,
);
