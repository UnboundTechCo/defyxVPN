import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/application/advertise_director.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_url.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fetches an in-house ad from the backend into the ads state, logging
/// each attempt and its outcome.
class InternalAdLoader {
  InternalAdLoader(this._analytics);

  final FirebaseAnalyticsService _analytics;

  /// Loads one ad. [onAccepted] runs just before a valid ad goes into the
  /// state. [shownAt] is 'connect' or 'return', for analytics.
  Future<AdLoadResult> load(
    Ref ref, {
    required String shownAt,
    required VoidCallback onAccepted,
  }) async {
    // Premium users see no ads, in-house ones included.
    if (!ref.read(adsAllowedProvider)) {
      return const AdLoadResult.failure(
        errorCode: 'PREMIUM',
        errorMessage: 'No ads for premium users',
      );
    }

    try {
      await _analytics.logEvent(
        name: 'ads_internal_ad_load_attempt',
        parameters: {'shown_at': shownAt},
      );

      // Load ad data from backend
      final adData = await AdvertiseDirector.getRandomCustomAd(ref);
      final imageUrl = adData['imageUrl'] ?? '';
      final clickUrl = adData['clickUrl'] ?? '';

      if (imageUrl.isEmpty) {
        return await _fail(
          ref,
          code: 'NO_AD',
          stateMessage: 'No internal ads available',
          resultMessage: 'No internal ads available',
          parameters: {'error_code': 'NO_AD'},
        );
      }

      // Validate URL format before using it (safety check for iOS network issue)
      if (!isWebImageUrl(imageUrl)) {
        return await _fail(
          ref,
          code: 'INVALID_URL',
          stateMessage: 'Invalid ad URL format',
          resultMessage: 'Invalid ad URL format: $imageUrl',
          parameters: {'error_code': 'INVALID_URL', 'url': imageUrl},
        );
      }

      await _analytics.logEvent(
        name: 'ads_internal_ad_load_success',
        parameters: {'shown_at': shownAt},
      );

      onAccepted();
      ref.read(adsProvider.notifier).setCustomAdData(imageUrl, clickUrl);
      return const AdLoadResult.success();
    } catch (e) {
      AppLog.error('Failed to load internal ad: $e');
      return _fail(
        ref,
        code: 'LOAD_ERROR',
        stateMessage: e.toString(),
        resultMessage: e.toString(),
        parameters: {'error': e.toString()},
      );
    }
  }

  Future<AdLoadResult> _fail(
    Ref ref, {
    required String code,
    required String stateMessage,
    required String resultMessage,
    required Map<String, String> parameters,
  }) async {
    await _analytics.logEvent(
      name: 'ads_internal_ad_load_failure',
      parameters: parameters,
    );
    ref
        .read(adsProvider.notifier)
        .setAdLoadFailed(errorCode: code, errorMessage: stateMessage);
    return AdLoadResult.failure(errorCode: code, errorMessage: resultMessage);
  }
}
