import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';

/// The countdown text, decided when the ad appears so it does not flip
/// halfway: an AdMob ad in the rotation after a disconnect that another one
/// will replace says "Next ad"; the last one of the rotation, and every other
/// ad, says "Closing". (Only if fetching the next ad fails does a "Next ad"
/// turn into "Closing", as the box will then close.)
String countdownLabel(AdsState state, {required bool nextAdExpected}) {
  final nextAdFollows = nextAdExpected && state.rotationCount < maxAdRotations;
  return nextAdFollows
      ? "Next ad in ${state.countdown}s"
      : "Closing in ${state.countdown}s";
}
