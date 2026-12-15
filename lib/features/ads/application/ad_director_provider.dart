import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/ads/application/ad_strategy_manager.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_strategy.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
export 'package:defyx_vpn/features/ads/application/ad_strategy_manager.dart';
export 'package:defyx_vpn/features/ads/domain/ad_environment.dart';

/// Provider for AdStrategyManager
///
/// Creates and manages the ad strategy manager instance.
/// The manager is created lazily when first accessed and disposed automatically.
///
/// Dependencies:
/// - adEnvironmentProvider: To determine which strategies to create
///
/// Lifecycle:
/// - Session-scoped provider (NOT autoDispose) to prevent recreation churn
/// - Manager holds static NativeAd which should persist across widget rebuilds
/// - ref.onDispose: Ensures manager.dispose() is called on app exit
final adStrategyManagerProvider = Provider<AdStrategyManager?>((ref) {
  // Wait for environment to be ready
  final environmentAsync = ref.watch(adEnvironmentProvider);

  return environmentAsync.when(
    data: (environment) {
      // Create manager with environment
      final manager = AdStrategyManager.create(
        ref: ref,
        environment: environment,
      );

      // Initialize strategies synchronously
      // (actual ad loading happens on connection changes, which is async)
      manager.initialize();

      // Disposed on app exit, and when the AdMob decision changes (the
      // manager is then rebuilt with or without the Google strategy).
      ref.onDispose(() {
        manager.dispose();
      });

      return manager;
    },
    loading: () {
      return null;
    },
    error: (error, stack) {
      return null;
    },
  );
});

/// Provider for active ad visibility
///
/// Returns true if there's an active ad strategy that should be displayed.
/// This is the single source of truth for ad container visibility.
///
/// Checks not just if a strategy exists, but if it has actually loaded an ad.
/// This prevents showing empty ad containers:
/// - When GoogleAdStrategy hasn't loaded yet (nativeAdIsLoaded = false)
/// - When InternalAdStrategy has no ad data (customImageUrl = null/empty)
final hasActiveAdProvider = Provider.autoDispose<bool>((ref) {
  if (!ref.watch(adsAllowedProvider)) return false; // Premium: no ads.
  final manager = ref.watch(adStrategyManagerProvider);
  final connectionState = ref.watch(conn.connectionStateProvider);
  final adsState = ref.watch(adsProvider);

  if (manager == null) {
    return false;
  }

  final activeStrategy = manager.getActiveStrategy(connectionState.status);

  if (activeStrategy == null) {
    return false;
  }

  // Check if the strategy has actually loaded an ad
  bool hasLoadedAd = false;

  if (activeStrategy is GoogleAdStrategy) {
    // GoogleAdStrategy: Check if ad is loaded (show immediately when disconnected)
    hasLoadedAd = adsState.nativeAdIsLoaded;
  } else if (activeStrategy is InternalAdStrategy) {
    // InternalAdStrategy: Must have custom ad image URL
    hasLoadedAd =
        adsState.customImageUrl != null && adsState.customImageUrl!.isNotEmpty;
  }

  return hasLoadedAd;
});
