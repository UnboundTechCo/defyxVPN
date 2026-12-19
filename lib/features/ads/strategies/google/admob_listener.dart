import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/google/ad_unit_ids.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The listener of one AdMob load: puts the ad in [slots] (held, or next
/// when [forRotation]), completes [completer], and logs the load, clicks,
/// impressions and revenue. A load from before a consent change
/// ([epoch] behind) is thrown away.
NativeAdListener adMobListener({
  required Ref ref,
  required AdMobSlots slots,
  required int epoch,
  required bool forRotation,
  required Completer<AdLoadResult> completer,
  required FirebaseAnalyticsService analytics,
}) {
  const logPrefix = '[LOAD]';
  return NativeAdListener(
    onAdLoaded: (ad) {
      // Requested under a consent that no longer holds.
      if (epoch != slots.consentEpoch) {
        AppLog.debug('$logPrefix Ad loaded after a consent change - dropped');
        ad.dispose();
        if (!completer.isCompleted) {
          completer.complete(
            AdLoadResult.failure(
              errorCode: AdMobSlots.consentChanged,
              errorMessage: 'Consent changed during the request',
            ),
          );
        }
        return;
      }
      AppLog.debug('$logPrefix Ad loaded successfully');

      if (forRotation) {
        slots.holdNext(ad as NativeAd);
      } else {
        // Hold it, unseen, for the connect tap.
        slots.hold(ad as NativeAd, DateTime.now());
      }

      // Log success
      analytics.logEvent(
        name: forRotation ? 'ad_preload_success' : 'ad_load_success',
        parameters: {
          'rotation_position': ref.read(adsProvider).rotationCount.toString(),
        },
      );

      if (!completer.isCompleted) {
        completer.complete(AdLoadResult.success());
      }
    },
    onAdFailedToLoad: (ad, error) {
      AppLog.error(
        '$logPrefix Ad failed to load: ${error.code} - ${error.message}',
      );
      ad.dispose();

      // Log failure
      analytics.logEvent(
        name: forRotation ? 'ad_preload_failure' : 'ad_load_failure',
        parameters: {
          'error_code': error.code.toString(),
          'error_message': error.message,
          'rotation_position': ref.read(adsProvider).rotationCount.toString(),
        },
      );

      if (!completer.isCompleted) {
        completer.complete(
          AdLoadResult.failure(
            errorCode: error.code.toString(),
            errorMessage: error.message,
          ),
        );
      }
    },
    onAdClicked: (ad) {
      final rotationPosition = ref.read(adsProvider).rotationCount;
      AppLog.debug('NativeAd clicked (rotation $rotationPosition)');
      analytics.logEvent(
        // Not 'ad_click': AdMob logs that itself when linked to Firebase.
        name: 'admob_ad_click',
        parameters: {
          'rotation_position': rotationPosition.toString(),
          // At the connect tap, or after a disconnect.
          'shown_at': slots.onScreenAfterDisconnect ? 'disconnect' : 'connect',
        },
      );
    },
    onAdImpression: (ad) {
      if (identical(ad, slots.ad)) slots.adSeen = true;
      final rotationPosition = ref.read(adsProvider).rotationCount;
      AppLog.debug('NativeAd impression (rotation $rotationPosition)');
      analytics.logEvent(
        // Not 'ad_impression': AdMob logs that itself (with revenue)
        // when linked to Firebase; the same name would double count.
        name: 'admob_ad_impression',
        parameters: {
          'rotation_position': rotationPosition.toString(),
          // At the connect tap, or after a disconnect.
          'shown_at': slots.onScreenAfterDisconnect ? 'disconnect' : 'connect',
          'ip_consistent': 'true',
        },
      );
    },
    onPaidEvent: (ad, valueMicros, precision, currencyCode) {
      final rotationPosition = ref.read(adsProvider).rotationCount;
      final revenueUsd = valueMicros / 1000000.0;
      final eCPM = revenueUsd * 1000;

      AppLog.debug(
        'Ad revenue earned: \$$revenueUsd USD (eCPM: \$$eCPM, rotation: $rotationPosition)',
      );

      analytics.logEvent(
        name: 'ad_revenue',
        parameters: {
          'value': revenueUsd.toString(),
          'currency': currencyCode,
          'precision': precision.toString(),
          'ecpm': eCPM.toStringAsFixed(2),
          'rotation_position': rotationPosition.toString(),
          'ad_unit_id': AdHelper.adUnitId,
        },
      );
    },
  );
}
