import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/domain/ad_consent_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';

/// One step of [AdTrackingPrompt]: the state to save, or null.
typedef TrackingStep =
    Future<AdReadinessState?> Function(AdReadinessState Function() current);

/// The iOS tracking (ATT) prompt as the ad readiness state records it.
/// Each step returns the state to save, or null when nothing changes
/// (Android has no ATT). [current] is read after the platform answers.
class AdTrackingPrompt {
  const AdTrackingPrompt(this._platform);

  final AdConsentPlatform _platform;

  /// The tracking status iOS reports now.
  Future<AdReadinessState?> check(AdReadinessState Function() current) async {
    if (!_platform.isIOS) return null;

    try {
      final status = await _platform.trackingStatus();
      AppLog.debug('ATT status checked: ${status.name}');
      return withTrackingStatus(current(), status);
    } catch (e) {
      AppLog.error('Failed to check ATT status: $e');
      return null;
    }
  }

  /// Shows the prompt, unless the user already answered it.
  Future<AdReadinessState?> request(AdReadinessState Function() current) async {
    if (!_platform.isIOS) return null;

    final att = current().attStatus;
    if (att != TrackingStatus.notDetermined) {
      AppLog.debug('ℹ ATT already determined: ${att.name}');
      return null;
    }

    try {
      AppLog.debug('Requesting ATT authorization...');
      final status = await _platform.requestTracking();
      AppLog.debug('ATT authorization result: ${status.name}');
      return withTrackingStatus(current(), status);
    } catch (e) {
      AppLog.error('Failed to request ATT authorization: $e');
      return current().copyWith(lastError: 'ATT request failed: $e');
    }
  }
}
