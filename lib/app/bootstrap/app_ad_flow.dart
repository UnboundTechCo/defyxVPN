import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/ads/data/ump_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Starts the consent check and AdMob setup once the app allows it, and
/// keeps loaded AdMob ads in step with consent.
class AppAdFlow {
  AppAdFlow(this._ref);

  final WidgetRef _ref;

  /// Registers the app-wide ad listeners. Call from the app's build.
  void listen() {
    // The AdMob decision can arrive after the privacy notice was accepted
    // (fresh install) or change when new server settings are saved. Listening
    // also creates the provider eagerly, without rebuilding the app.
    _ref.listen(adEnvironmentProvider, (previous, next) => maybeStart());

    // Ads only for users known not to be premium. Once that is known (the
    // settings loaded, or a plan ended), set ads up and fill the box. Not
    // within the notice: it can come while the ad manager is being built
    // (its start-up load asks whether ads are allowed), and the manager
    // cannot be read, nor other providers changed, until that build ends.
    _ref.listen(adsAllowedProvider, (previous, allowed) {
      if (!allowed) return;
      Future.microtask(() {
        if (!_ref.context.mounted) return;
        maybeStart();
        _ref.read(adStrategyManagerProvider)?.preloadGoogleAd();
      });
    });

    // Single listener for ad readiness state changes
    _ref.listen(adReadinessCoordinatorProvider, (previous, next) {
      if (previous == null) return;

      // When canInitializeAdMob transitions to true, start the flow
      if (next.canInitializeAdMob && !previous.canInitializeAdMob) {
        maybeStart();
      }

      // The consent the loaded AdMob ads were requested with no longer holds
      // (the launch's consent refresh withdrew it, or a form was answered
      // again): drop them, shown or held. Loads again once allowed.
      if (previous.canLoadAds && !next.canLoadAds) {
        _ref.read(adStrategyManagerProvider)?.dropGoogleAds();
      }

      // When consent completes and we're disconnected, retry ad load
      if (next.canLoadAds && !previous.canLoadAds) {
        final connectionState = _ref.read(conn.connectionStateProvider).status;
        if (connectionState == conn.ConnectionStatus.disconnected) {
          AppLog.debug('Consent complete & disconnected - triggering ad load');
          Future.delayed(const Duration(milliseconds: 100), () {
            _ref.read(adStrategyManagerProvider)?.preloadGoogleAd();
          });
        }
      }
    });
  }

  /// Runs the consent check and AdMob setup once both the AdMob decision and
  /// the privacy notice allow it. Safe to call repeatedly: the coordinator
  /// runs the flow once per launch.
  void maybeStart() {
    // Premium users get no ads, so no ad consent form or AdMob setup either.
    if (!_ref.read(adsAllowedProvider)) return;
    final environment = _ref.read(adEnvironmentProvider).valueOrNull;
    if (environment == null) return; // Server settings not saved yet.
    if (!environment.shouldInitializeAdMob) {
      AppLog.debug('Using in-house ads only ($environment)');
      return;
    }
    if (!_ref.read(adReadinessCoordinatorProvider).canInitializeAdMob) return;
    _initialize();
  }

  /// Initialize ad flow using the coordinator
  void _initialize() {
    final coordinator = _ref.read(adReadinessCoordinatorProvider.notifier);
    final umpService = _ref.read(umpServiceProvider);

    coordinator.initializeAdFlow(
      // Returns whether a consent form was shown.
      onRunUMP: (shouldRequestUMP) async {
        if (!shouldRequestUMP) return false;
        return umpService.requestConsentWithATT(ref: _ref, onDone: () {});
      },
    );
  }
}
