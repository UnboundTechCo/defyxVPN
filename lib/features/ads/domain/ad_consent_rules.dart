import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';

/// Whether the UMP consent check should run. Android always runs it. iOS
/// skips it once the user declined tracking (Apple compliance), but still
/// runs it while the tracking prompt is unanswered.
bool shouldRequestUmp(TrackingStatus att, {required bool isIOS}) {
  if (!isIOS) return true;
  return att != TrackingStatus.denied && att != TrackingStatus.restricted;
}

/// [state] as Android sees it: no tracking prompt, so tracking is allowed.
AdReadinessState withTrackingAllowed(AdReadinessState state) => state.copyWith(
  attStatus: TrackingStatus.authorized,
  canUsePersonalizedAds: true,
);

/// [state] after the tracking prompt reported [status].
AdReadinessState withTrackingStatus(
  AdReadinessState state,
  TrackingStatus status,
) => state.copyWith(
  attStatus: status,
  canUsePersonalizedAds: status == TrackingStatus.authorized,
);

/// Ad state saved by versions before ad_readiness_state_v1, under three
/// separate keys.
class LegacyAdReadiness {
  const LegacyAdReadiness({
    required this.privacyShown,
    required this.vpnSetup,
    required this.attStatus,
  });

  final bool privacyShown;
  final bool vpnSetup;

  /// The old TrackingStatus index, if one was saved.
  final int? attStatus;

  /// True when any of the old keys held something worth migrating.
  bool get hasAny => privacyShown || vpnSetup || attStatus != null;

  /// The state these old values stand for. Consent and the AdMob setup
  /// start over.
  AdReadinessState migrate({required bool isIOS}) => AdReadinessState(
    privacyAccepted: privacyShown || vpnSetup,
    attStatus: _trackingStatus(isIOS),
    canUsePersonalizedAds: attStatus == TrackingStatus.authorized.index,
  );

  TrackingStatus _trackingStatus(bool isIOS) {
    final index = attStatus;
    if (index != null && index >= 0 && index < TrackingStatus.values.length) {
      return TrackingStatus.values[index];
    }
    return isIOS ? TrackingStatus.notDetermined : TrackingStatus.authorized;
  }
}
