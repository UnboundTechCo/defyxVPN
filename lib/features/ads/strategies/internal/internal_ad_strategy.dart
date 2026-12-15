import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ads_state.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/presentation/internal_ad_view.dart';
import 'package:defyx_vpn/features/ads/strategies/ad_loading_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/ad_click_opener.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_connection_policy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_loader.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_url.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-house ads from the app's own backend, for every user, shown only
/// while connected: one when the connection comes up, and one for a user
/// back in the app at most every few minutes (see
/// AdStrategyManager.onAppReturned). Does not manage AdMob ads.
class InternalAdStrategy implements AdLoadingStrategy {
  bool _internalAdImageFailed = false;
  final FirebaseAnalyticsService _analytics = FirebaseAnalyticsService();
  // Where the ad on screen was shown, for analytics: 'connect' (the
  // connection came up) or 'return' (back in the app while connected).
  String _shownAt = 'connect';

  // Visual properties
  final Color backgroundColor;
  final double cornerRadius;

  InternalAdStrategy({
    this.backgroundColor = const Color(0xFF19312F),
    this.cornerRadius = 10.0,
  });

  @override
  String get strategyName => 'Internal Ads';

  @override
  Future<void> initialize(Ref ref, {OnFallbackNeeded? onFallbackNeeded}) async {
    // Internal ads don't need fallback callback (they are the fallback)

    // DON'T load ad on initialization - let connection state changes handle it
    // This prevents race conditions
  }

  @override
  Future<AdLoadResult> loadAd({required Ref ref}) =>
      _load(ref, shownAt: 'connect');

  /// Shows an in-house ad now, for a connected user back in the app (see
  /// AdStrategyManager.onAppReturned).
  Future<void> showOnReturn(Ref ref) async {
    final result = await _load(ref, shownAt: 'return');
    if (!result.success) return;
    final ads = ref.read(adsProvider.notifier);
    // Disconnected while it loaded: no in-house ad then.
    if (ref.read(connectionStateProvider).status !=
        ConnectionStatus.connected) {
      ads.clearCustomAdData();
      return;
    }
    ads.startCountdownTimer();
  }

  Future<AdLoadResult> _load(Ref ref, {required String shownAt}) =>
      InternalAdLoader(_analytics).load(
        ref,
        shownAt: shownAt,
        onAccepted: () {
          // Reset failure flag for new ad attempt
          _internalAdImageFailed = false;
          _shownAt = shownAt;
        },
      );

  @override
  Widget buildAdWidget({
    required BuildContext context,
    required AdsState state,
    required double cornerRadius,
  }) {
    final imageUrl = state.customImageUrl ?? '';
    final clickUrl = state.customClickUrl ?? '';

    // Validate URL format before rendering (defensive check to prevent iOS file:/// error)
    // CRITICAL: Never pass empty or malformed URLs to Image.network on iOS
    // iOS incorrectly resolves empty strings as file:/// URIs causing crashes
    if (imageUrl.isEmpty || !isWebImageUrl(imageUrl)) {
      if (imageUrl.isNotEmpty) {
        AppLog.warning(
          'Invalid URL in buildAdWidget, refusing to render: $imageUrl',
        );
      }
      return const SizedBox.shrink();
    }

    return InternalAdView(
      imageUrl: imageUrl,
      backgroundColor: backgroundColor,
      onTap: () =>
          openAdClickUrl(clickUrl, shownAt: _shownAt, analytics: _analytics),
      onImageError: (error) => _handleImageError(context, imageUrl, error),
    );
  }

  /// Hides the ad box when its picture cannot be loaded. Runs once per ad.
  void _handleImageError(BuildContext context, String imageUrl, Object error) {
    AppLog.error('Failed to load internal ad image from: $imageUrl');
    AppLog.error('   Error: $error');

    if (_internalAdImageFailed) return;
    _internalAdImageFailed = true;

    // Deferred: this runs while the image widget is building.
    Future(() {
      if (!context.mounted) return;
      final container = ProviderScope.containerOf(context, listen: false);
      _analytics.logEvent(
        name: 'ads_internal_ad_image_failure',
        parameters: {'image_url': imageUrl, 'error': error.toString()},
      );

      // Clear all ad data so the container disappears completely
      AppLog.error('Clearing ad data due to image load failure');
      container.read(adsProvider.notifier).clearCustomAdData();
    });
  }

  @override
  void onConnectionStateChanged({
    required Ref ref,
    required ConnectionStatus previous,
    required ConnectionStatus current,
    required bool hasInitialized,
    required Function() onRefreshNeeded,
  }) {
    AppLog.debug(
      'InternalAdStrategy connection: ${previous.name} -> ${current.name}',
    );

    final action = internalAdActionFor(previous, current);
    if (action == InternalAdAction.showAfterDelay) {
      AppLog.debug(
        'Connected - will load internal ad after network routing stabilizes',
      );

      // iOS FIX: Add delay to allow VPN network routing to fully establish
      // Without this delay, Image.network may incorrectly resolve HTTPS URLs as file:// URIs
      // causing "No host specified in URI file:///..." errors on first connection
      // Also allows time for VPN tunnel to stabilize (tun2socks, ping refresh, SSL/TLS)
      Future.delayed(const Duration(milliseconds: 2500), () {
        // Disconnected (or switching) in the meantime: no ad for a
        // connection that is gone.
        if (ref.read(connectionStateProvider).status !=
            ConnectionStatus.connected) {
          return;
        }
        // One came up meanwhile (the user came back to the app).
        if ((ref.read(adsProvider).customImageUrl ?? '').isNotEmpty) return;
        AppLog.debug(
          'Network routing delay complete (2.5s) - loading fresh internal ad',
        );

        // Load fresh internal ad
        loadAd(ref: ref).then((result) {
          if (result.success) {
            AppLog.debug('Fresh internal ad loaded - starting countdown');
            ref.read(adsProvider.notifier).startCountdownTimer();
          }
        });
      });
      return;
    }

    // Disconnected: the AdMob strategy takes over where AdMob runs.
    if (action == InternalAdAction.clear) {
      AppLog.debug('Disconnected - clearing internal ad');
      ref.read(adsProvider.notifier).stopCountdownTimer();
      ref.read(adsProvider.notifier).clearCustomAdData();
    }
  }

  @override
  bool shouldLoadNewAd(AdsState state) {
    // Internal ads don't auto-refresh
    return false;
  }

  @override
  void dispose() {
    // Nothing to dispose for internal ads
  }
}
