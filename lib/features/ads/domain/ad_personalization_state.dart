import 'package:app_tracking_transparency/app_tracking_transparency.dart';

/// Ad personalization state based on ATT authorization
class AdPersonalizationState {
  final TrackingStatus attStatus;
  final bool canUsePersonalizedAds;
  final DateTime? lastChecked;
  final bool consentFlowComplete;
  final bool vpnProfileSetup;
  final bool adMobInitializationStarted;

  const AdPersonalizationState({
    required this.attStatus,
    required this.canUsePersonalizedAds,
    this.lastChecked,
    this.consentFlowComplete = false,
    this.vpnProfileSetup = false,
    this.adMobInitializationStarted = false,
  });

  AdPersonalizationState copyWith({
    TrackingStatus? attStatus,
    bool? canUsePersonalizedAds,
    DateTime? lastChecked,
    bool? consentFlowComplete,
    bool? vpnProfileSetup,
    bool? adMobInitializationStarted,
  }) {
    return AdPersonalizationState(
      attStatus: attStatus ?? this.attStatus,
      canUsePersonalizedAds:
          canUsePersonalizedAds ?? this.canUsePersonalizedAds,
      lastChecked: lastChecked ?? this.lastChecked,
      consentFlowComplete: consentFlowComplete ?? this.consentFlowComplete,
      vpnProfileSetup: vpnProfileSetup ?? this.vpnProfileSetup,
      adMobInitializationStarted:
          adMobInitializationStarted ?? this.adMobInitializationStarted,
    );
  }

  /// Initial state - not determined yet
  factory AdPersonalizationState.initial() {
    return const AdPersonalizationState(
      attStatus: TrackingStatus.notDetermined,
      canUsePersonalizedAds: false,
      lastChecked: null,
      consentFlowComplete: false,
      vpnProfileSetup: false,
      adMobInitializationStarted: false,
    );
  }
}
