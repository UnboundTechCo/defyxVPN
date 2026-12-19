import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/data/ad_consent_platform.dart';
import 'package:defyx_vpn/features/ads/domain/ad_consent_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';

/// What the consent flow drives: the readiness state and its steps.
abstract interface class AdFlowSteps {
  AdReadinessState get current;

  /// Counts an attempt and clears the last error.
  Future<void> recordAttempt();

  Future<void> recordError(String error);

  /// Sets AdMob up; calls while one runs join it.
  Future<void> markConsentComplete();

  /// Stops ad loading until consent completes again.
  void revokeConsent();

  Future<void> checkATTStatus();

  Future<void> requestATTAuthorization();
}

/// One run of UMP → ATT → AdMob setup.
class AdConsentFlow {
  AdConsentFlow(this._steps, this._platform);

  final AdFlowSteps _steps;
  final AdConsentPlatform _platform;

  /// [onRunUMP] runs the consent refresh and returns whether a consent form
  /// was shown.
  Future<void> run(
    Future<bool> Function(bool shouldRequestUMP) onRunUMP,
  ) async {
    final state = _steps.current;
    if (!state.canInitializeAdMob) {
      AppLog.warning('Cannot initialize AdMob yet: $state');
      return;
    }
    if (state.adMobInitialized) {
      AppLog.debug('ℹ AdMob already initialized');
      return;
    }

    AppLog.debug('Starting ad initialization flow...');
    await _steps.recordAttempt();

    try {
      // Step 1: Determine if UMP should run and run UMP flow FIRST (GDPR prompt)
      final att = _steps.current.attStatus;
      final shouldRequestUMP = shouldRequestUmp(att, isIOS: _platform.isIOS);
      AppLog.debug(
        '🔍 Should request UMP: $shouldRequestUMP (ATT: ${att.name})',
      );

      // Consent the user gave in an earlier session, as UMP itself reports
      // it, already allows ad requests: set AdMob up now, so the first ad
      // loads while the consent refresh below runs (Google's recommended
      // start). Never on a fresh install (UMP has no answer yet) and never
      // before the iOS tracking prompt was answered. If the refresh
      // withdraws the permission or shows a form, whatever loaded meanwhile
      // is dropped below.
      Future<void>? earlyStart;
      if (shouldRequestUMP && await _consentFromEarlierSession()) {
        AppLog.debug('UMP: consent from an earlier session - AdMob starts now');
        earlyStart = _steps.markConsentComplete();
      }

      final formShown = await onRunUMP(shouldRequestUMP);

      // Google's rule: request ads only when UMP says so. False when consent
      // is required but was not collected (e.g. the form failed to load);
      // the next launch asks again.
      if (shouldRequestUMP && !await _platform.canRequestAds()) {
        AppLog.debug('UMP: ads may not be requested yet - AdMob stays off');
        if (earlyStart != null) {
          await earlyStart;
          _steps.revokeConsent();
        }
        await _steps.recordError('UMP consent not obtained');
        return;
      }

      // A form was shown, so the user's new answer governs: ads loaded with
      // the earlier one are dropped and loaded again with this one.
      if (earlyStart != null && formShown) {
        await earlyStart;
        AppLog.debug('UMP: consent answered again - reloading AdMob ads');
        _steps.revokeConsent();
      }

      if (_platform.isIOS) {
        // Step 2: iOS shows the tracking prompt next; let the consent
        // form's dismiss animation finish first.
        if (formShown) await Future.delayed(const Duration(milliseconds: 500));

        // Step 3: ATT permission request SECOND (iOS only)
        await _steps.checkATTStatus();
        if (_steps.current.attStatus == TrackingStatus.notDetermined) {
          await _steps.requestATTAuthorization();
        }
      }

      // Step 4: Mark consent flow complete & initialize AdMob SDK
      await _steps.markConsentComplete();
    } catch (e, stack) {
      AppLog.error('Ad initialization flow failed: $e');
      AppLog.debug(stack.toString());
      // Don't throw - allow retry
      await _steps.recordError(e.toString());
    }
  }

  /// UMP's own answer from an earlier session, before this launch's refresh:
  /// whether it allows ad requests (consent obtained, or not required where
  /// the user is). On iOS also the tracking prompt must have been answered.
  Future<bool> _consentFromEarlierSession() async {
    if (_platform.isIOS &&
        _steps.current.attStatus == TrackingStatus.notDetermined) {
      return false;
    }
    try {
      return await _platform.canRequestAds();
    } catch (e) {
      AppLog.error('UMP: earlier consent unknown ($e)');
      return false;
    }
  }
}
