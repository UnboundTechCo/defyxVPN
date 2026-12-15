import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/data/ad_personalization_store.dart';
import 'package:defyx_vpn/features/ads/domain/ad_personalization_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:defyx_vpn/features/ads/domain/ad_personalization_state.dart';

/// Notifier for managing ad personalization state
class AdPersonalizationNotifier extends StateNotifier<AdPersonalizationState> {
  AdPersonalizationNotifier({
    AdPersonalizationStore store = const AdPersonalizationStore(),
    AdConsentPlatform platform = const AdConsentPlatform(),
  }) : _store = store,
       _platform = platform,
       super(AdPersonalizationState.initial()) {
    _loadPersistedState();
  }

  final AdPersonalizationStore _store;
  final AdConsentPlatform _platform;

  /// Load persisted ATT status on initialization
  Future<void> _loadPersistedState() async {
    try {
      final saved = await _store.read();
      final storedStatus = saved.attStatus;
      final storedVpnSetup = saved.vpnProfileSetup;

      // Android doesn't have ATT - always default to authorized
      if (!_platform.isIOS) {
        state = state.copyWith(
          attStatus: TrackingStatus.authorized,
          canUsePersonalizedAds: true,
          lastChecked: DateTime.now(),
          vpnProfileSetup: storedVpnSetup ?? false,
        );
        await _persistState(); // Persist Android default
        debugPrint(
          'Android: Set ATT to authorized, vpnProfileSetup=${storedVpnSetup ?? false}',
        );
        return;
      }

      // iOS: Load persisted ATT status
      if (storedStatus != null) {
        final status = TrackingStatus.values[storedStatus];
        final canPersonalize = status == TrackingStatus.authorized;

        state = state.copyWith(
          attStatus: status,
          canUsePersonalizedAds: canPersonalize,
          lastChecked: DateTime.now(),
          vpnProfileSetup: storedVpnSetup ?? false,
        );

        debugPrint(
          'Loaded persisted ATT status: ${status.name}, canPersonalize=$canPersonalize, vpnProfileSetup=${storedVpnSetup ?? false}',
        );
      } else if (storedVpnSetup != null) {
        // Load VPN setup flag even if ATT status not stored yet
        state = state.copyWith(vpnProfileSetup: storedVpnSetup);
        debugPrint('Loaded persisted VPN profile setup: $storedVpnSetup');
      }
    } catch (e) {
      debugPrint('Failed to load persisted ATT state: $e');
    }
  }

  /// Check current ATT status (iOS only)
  Future<void> checkTrackingStatus() async {
    if (!_platform.isIOS) {
      // Android doesn't have ATT - always allow personalized ads
      state = state.copyWith(
        attStatus: TrackingStatus.authorized,
        canUsePersonalizedAds: true,
        lastChecked: DateTime.now(),
      );
      await _persistState();
      return;
    }

    try {
      final status = await _platform.trackingStatus();
      final canPersonalize = status == TrackingStatus.authorized;

      state = state.copyWith(
        attStatus: status,
        canUsePersonalizedAds: canPersonalize,
        lastChecked: DateTime.now(),
      );

      await _persistState();
      debugPrint(
        'ATT status checked: ${status.name}, canPersonalize=$canPersonalize',
      );
    } catch (e) {
      debugPrint('Failed to check ATT status: $e');
    }
  }

  /// Request ATT authorization (iOS only)
  Future<TrackingStatus> requestATT() async {
    if (!_platform.isIOS) {
      debugPrint('Skipping ATT request (not iOS)');
      return TrackingStatus.authorized;
    }

    try {
      final status = await _platform.requestTracking();
      final canPersonalize = status == TrackingStatus.authorized;

      state = state.copyWith(
        attStatus: status,
        canUsePersonalizedAds: canPersonalize,
        lastChecked: DateTime.now(),
      );

      await _persistState();
      debugPrint(
        'ATT Authorization: ${status.name}, canPersonalize=$canPersonalize',
      );

      return status;
    } catch (e) {
      debugPrint('ATT request failed: $e');
      return TrackingStatus.notDetermined;
    }
  }

  /// Persist ATT state to SharedPreferences
  Future<void> _persistState() => _store.save(state);

  /// Check if we should request UMP consent
  /// Returns false if ATT was denied (Apple compliance)
  bool get shouldRequestUMP {
    // Android - always request UMP (GDPR compliance)
    if (!_platform.isIOS) return true;

    // iOS - only request UMP if ATT authorized
    // This prevents "asking for tracking twice" (Apple guideline 5.1.2)
    final shouldRequest = state.attStatus == TrackingStatus.authorized;

    if (!shouldRequest) {
      debugPrint(
        'Skipping UMP request (ATT not authorized: ${state.attStatus.name})',
      );
    }

    return shouldRequest;
  }

  /// Get extras for AdRequest
  Map<String, String> getAdRequestExtras() {
    return {
      'npa': state.canUsePersonalizedAds ? '0' : '1',
      'att_status': state.attStatus.name,
    };
  }

  /// Mark consent flow as complete (called after ATT/UMP finish)
  void markConsentFlowComplete() {
    state = state.copyWith(consentFlowComplete: true);
    debugPrint('Consent flow marked as complete');
  }

  /// Mark VPN profile as setup (called after privacy notice accepted and VPN initialized)
  void markVpnProfileSetup() {
    state = state.copyWith(vpnProfileSetup: true);
    debugPrint('VPN profile setup complete');
    _persistState(); // Persist immediately to survive app restarts
  }

  /// Mark AdMob initialization as started (prevents duplicate initialization)
  void markAdMobInitializationStarted() {
    state = state.copyWith(adMobInitializationStarted: true);
    debugPrint('AdMob initialization started');
  }
}

/// Provider for ad personalization state
final adPersonalizationProvider =
    StateNotifierProvider<AdPersonalizationNotifier, AdPersonalizationState>((
      ref,
    ) {
      return AdPersonalizationNotifier();
    });
