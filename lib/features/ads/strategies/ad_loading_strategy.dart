import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';

/// Callback for fallback to internal ads when primary ad strategy fails
typedef OnFallbackNeeded = void Function();

/// Abstract strategy for loading different types of ads
abstract class AdLoadingStrategy {
  /// Initialize the strategy (called once in initState)
  Future<void> initialize(Ref ref, {OnFallbackNeeded? onFallbackNeeded});

  /// Load an ad
  Future<AdLoadResult> loadAd({required Ref ref});

  /// Build the ad content widget
  Widget buildAdWidget({
    required BuildContext context,
    required AdsState state,
    required double cornerRadius,
  });

  /// Handle VPN connection state changes
  void onConnectionStateChanged({
    required Ref ref,
    required ConnectionStatus previous,
    required ConnectionStatus current,
    required bool hasInitialized,
    required Function() onRefreshNeeded,
  });

  /// Check if a new ad should be loaded
  bool shouldLoadNewAd(AdsState state);

  /// Cleanup resources
  void dispose();

  /// Get the name of this strategy (for debugging)
  String get strategyName;
}
