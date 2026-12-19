import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/ads/strategies/google/ad_unit_ids.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_listener.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_preflight.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_request.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Loads one AdMob native ad into [AdMobSlots]: held for the connect tap,
/// or as the next ad when [load]'s `forRotation` is set. Never shows it.
class AdMobLoader {
  AdMobLoader(this._slots);

  final AdMobSlots _slots;

  /// Loads an ad; [replaced] says whether the strategy that asked is gone,
  /// so its Ref may no longer be read.
  Future<AdLoadResult> load(
    Ref ref, {
    bool forRotation = false,
    required bool Function() replaced,
  }) async {
    const logPrefix = '[LOAD]';
    final epoch = _slots.consentEpoch;

    final blocked = await adMobPreflight(ref, replaced: replaced);
    if (blocked != null) return blocked;

    try {
      final adUnitId = AdHelper.adUnitId;
      if (adUnitId.isEmpty) {
        AppLog.debug('$logPrefix No ad unit ID configured for this platform');
        return AdLoadResult.failure(
          errorCode: 'NO_AD_UNIT_ID',
          errorMessage: 'No ad unit ID configured',
        );
      }

      // Check network connectivity
      final network = VpnPorts.network;
      final hasNetwork = await network.checkConnectivity();
      if (replaced()) return adMobReplacedWhileLoading();
      if (!hasNetwork) {
        AppLog.debug('$logPrefix No network connectivity');
        return AdLoadResult.failure(
          errorCode: '2',
          errorMessage: 'Network unavailable',
        );
      }

      // Analytics
      final analytics = FirebaseAnalyticsService();
      await analytics.logEvent(
        name: forRotation ? 'ad_preload_attempt' : 'ad_load_attempt',
        parameters: {
          'rotation_position': ref.read(adsProvider).rotationCount.toString(),
        },
      );

      // Create ad with listener
      final completer = Completer<AdLoadResult>();

      // The consent changed during the checks above.
      if (epoch != _slots.consentEpoch) {
        return AdLoadResult.failure(
          errorCode: AdMobSlots.consentChanged,
          errorMessage: 'Consent changed before the request',
        );
      }

      final ad = NativeAd(
        adUnitId: adUnitId,
        listener: adMobListener(
          ref: ref,
          slots: _slots,
          epoch: epoch,
          forRotation: forRotation,
          completer: completer,
          analytics: analytics,
        ),
        request: adMobRequest(
          ref
              .read(adReadinessCoordinatorProvider.notifier)
              .getAdRequestExtras(),
        ),
        // Our own card on both platforms (DefyxNativeAdFactory: Android's in
        // DefyxNativeAdFactory.kt, iOS's in AppDelegate.swift). Google's
        // medium template is too tall for the box; ours fills it, and turns
        // side by side in a short box to keep the media at AdMob's minimum
        // size.
        factoryId: 'defyxNative',
      );

      // Load ad
      AppLog.debug('Loading ad from AdMob...');
      ad.load();

      // Wait for result
      return await completer.future;
    } catch (e) {
      AppLog.error('Error creating NativeAd: $e');
      return AdLoadResult.failure(errorCode: '0', errorMessage: e.toString());
    }
  }
}
