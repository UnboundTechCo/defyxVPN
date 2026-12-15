import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ad_consent_flow.dart';
import 'package:defyx_vpn/features/ads/application/ad_tracking_prompt.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/data/ad_readiness_store.dart';
import 'package:defyx_vpn/features/ads/domain/ad_consent_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Single source of truth for ad readiness and consent. Runs ATT → UMP →
/// AdMob setup once per launch through [AdConsentFlow].
class AdReadinessCoordinator extends Notifier<AdReadinessState>
    implements AdFlowSteps {
  // Sets the AdMob SDK up (MobileAds.initialize); replaceable in tests.
  final Future<void> Function() _initializeSdk;
  final AdReadinessStore _store;
  final AdConsentPlatform _platform;

  AdReadinessCoordinator({
    Future<void> Function()? initializeSdk,
    AdReadinessStore store = const AdReadinessStore(),
    AdConsentPlatform platform = const AdConsentPlatform(),
  }) : _initializeSdk =
           initializeSdk ?? (() => MobileAds.instance.initialize()),
       _store = store,
       _platform = platform;

  @override
  AdReadinessState build() {
    _loadPersistedState();
    return AdReadinessState.initial();
  }

  /// Load persisted state and migrate from old keys if needed
  Future<void> _loadPersistedState() async {
    try {
      final saved = await _store.load();
      if (saved != null) {
        state = saved;
        // Android doesn't have ATT - always set to authorized
        if (!_platform.isIOS && state.attStatus != TrackingStatus.authorized) {
          state = withTrackingAllowed(state);
          await _persistState();
        }
        return;
      }

      final legacy = await _store.readLegacy();
      if (legacy != null) {
        AppLog.debug('Migrating old ad state to new format...');
        state = legacy.migrate(isIOS: _platform.isIOS);
        await _persistState();
        await _store.removeLegacy();
        AppLog.debug('Migration complete: $state');
      } else if (!_platform.isIOS) {
        // Fresh install - Android defaults to authorized
        state = withTrackingAllowed(state);
        await _persistState();
      }
    } catch (e, stack) {
      AppLog.error('Failed to load ad readiness state: $e');
      AppLog.debug(stack.toString());
    }
  }

  Future<void> _persistState() => _store.save(state);

  /// The entry point after the privacy notice was accepted.
  Future<void> markPrivacyAccepted() async {
    state = state.copyWith(privacyAccepted: true, lastError: null);
    await _persistState();
    AppLog.debug('Privacy gate unlocked - can now initialize AdMob');
  }

  /// Check ATT authorization status (iOS only; Android has no ATT)
  @override
  Future<void> checkATTStatus() => _applyTracking(_tracking.check);

  /// Request ATT authorization (iOS only)
  @override
  Future<void> requestATTAuthorization() => _applyTracking(_tracking.request);

  AdTrackingPrompt get _tracking => AdTrackingPrompt(_platform);
  Future<void> _applyTracking(TrackingStep step) async {
    final next = await step(() => state);
    if (next == null) return;
    state = next;
    await _persistState();
  }

  Future<void>? _adFlow;

  /// UMP -> ATT -> AdMob setup, once per launch (see [AdConsentFlow]); a
  /// call while the flow runs joins it. [onRunUMP] runs the consent refresh
  /// and returns whether a consent form was shown.
  Future<void> initializeAdFlow({
    required Future<bool> Function(bool shouldRequestUMP) onRunUMP,
  }) {
    return _adFlow ??= AdConsentFlow(
      this,
      _platform,
    ).run(onRunUMP).whenComplete(() => _adFlow = null);
  }

  @override
  AdReadinessState get current => state;

  @override
  Future<void> recordAttempt() {
    state = state.copyWith(
      initAttempts: state.initAttempts + 1,
      lastError: null,
    );
    return _persistState();
  }

  @override
  Future<void> recordError(String error) {
    state = state.copyWith(lastError: error);
    return _persistState();
  }

  /// Ads may no longer be requested on the consent they started with: ad
  /// loading stops until the flow completes again, and the App drops the
  /// ads loaded so far.
  @override
  void revokeConsent() {
    state = state.copyWith(consentComplete: false, adMobInitialized: false);
  }

  Future<void>? _completing;

  /// Mark consent flow as complete and initialize AdMob SDK. Calls while
  /// one runs join it.
  @override
  Future<void> markConsentComplete() =>
      _completing ??= _completeConsent().whenComplete(() => _completing = null);

  Future<void> _completeConsent() async {
    if (state.consentComplete) {
      AppLog.debug('ℹ Consent already marked complete');
      return;
    }
    try {
      AppLog.debug('Marking consent complete - Initializing AdMob SDK...');
      await _initializeSdk();
      state = state.copyWith(
        consentComplete: true,
        adMobInitialized: true,
        lastError: null,
        initAttempts: 0, // Reset on success
      );
      await _persistState();
      AppLog.debug('AdMob initialized successfully - ads can now load');
    } catch (e, stack) {
      AppLog.error('Failed to initialize AdMob: $e');
      AppLog.debug(stack.toString());
      state = state.copyWith(lastError: 'AdMob init failed: $e');
      await _persistState();
    }
  }

  /// Get ad request extras for AdMob. No 'npa': personalization follows the
  /// UMP consent, and the SDK applies the iOS tracking answer itself.
  Map<String, String> getAdRequestExtras() => {
    'att_status': state.attStatus.name,
  };
}

/// Provider for ad readiness coordinator
final adReadinessCoordinatorProvider =
    NotifierProvider<AdReadinessCoordinator, AdReadinessState>(
      AdReadinessCoordinator.new,
    );
