import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const _logPrefix = '[LOAD]';

/// States in which the tunnel carries no traffic, so a request goes out
/// with the real IP.
bool adMobTunnelDown(ConnectionStatus status) =>
    status == ConnectionStatus.disconnected || status == ConnectionStatus.error;

/// The ad environment changed while a load waited: Riverpod disposed the
/// strategy right away, but builds the next one later, and until then it
/// refuses reads through the old Ref (an assertion, so in debug builds).
AdLoadResult adMobReplacedWhileLoading() => AdLoadResult.failure(
  errorCode: 'REPLACED',
  errorMessage: 'The ad strategy was replaced while loading',
);

/// Why no AdMob request may go out now, or null when one may: premium,
/// the SDK not set up, consent pending, or the tunnel (possibly) up.
/// [replaced] says whether the strategy that asked is gone.
Future<AdLoadResult?> adMobPreflight(
  Ref ref, {
  required bool Function() replaced,
}) async {
  // Premium users never see ads (nor users whose status is not known yet);
  // a request would only be thrown away.
  if (!ref.read(adsAllowedProvider)) {
    AppLog.debug('$_logPrefix Premium or unknown premium status - no request');
    return AdLoadResult.failure(
      errorCode: 'PREMIUM',
      errorMessage: 'No ads for premium users',
    );
  }

  // CRITICAL: Wait for AdMob SDK to be initialized first
  try {
    final versionString = await MobileAds.instance.getVersionString();
    if (versionString.isEmpty) {
      AppLog.warning('$_logPrefix AdMob SDK not initialized yet - skipping');
      return AdLoadResult.failure(
        errorCode: 'SDK_NOT_READY',
        errorMessage: 'AdMob SDK not initialized',
      );
    }
  } catch (e) {
    AppLog.error('$_logPrefix AdMob SDK check failed: $e');
    return AdLoadResult.failure(
      errorCode: 'SDK_NOT_READY',
      errorMessage: 'AdMob SDK not ready: $e',
    );
  }

  if (replaced()) return adMobReplacedWhileLoading();

  // CRITICAL: Check ad readiness (privacy accepted + consent complete + AdMob initialized)
  final adReadiness = ref.read(adReadinessCoordinatorProvider);
  if (!adReadiness.canLoadAds) {
    AppLog.debug('$_logPrefix Ads not ready yet: $adReadiness');
    return AdLoadResult.failure(
      errorCode: 'AD_READINESS_PENDING',
      errorMessage: 'Privacy/consent/initialization not complete',
    );
  }

  // CRITICAL: requests only with the real IP - never once connecting.
  if (!adMobTunnelDown(ref.read(connectionStateProvider).status)) {
    AppLog.warning(
      '$_logPrefix Skipping - connecting or connected (need real IP)',
    );
    return AdLoadResult.failure(
      errorCode: 'CONNECTED',
      errorMessage: 'Ads load only while the VPN is down',
    );
  }

  // The app's own state can lag behind the VPN: reopened while the VPN
  // still runs, it starts as "disconnected" until the status check. Ask
  // the VPN itself right before the request.
  try {
    if (await VpnPorts.status.getVpnStatus() == 'connected') {
      AppLog.warning('$_logPrefix Skipping - the VPN is up (need real IP)');
      return AdLoadResult.failure(
        errorCode: 'CONNECTED',
        errorMessage: 'Ads load only while the VPN is down',
      );
    }
  } catch (e) {
    AppLog.error('$_logPrefix VPN status unknown ($e) - no request');
    return AdLoadResult.failure(
      errorCode: 'VPN_STATUS_UNKNOWN',
      errorMessage: 'VPN status unknown',
    );
  }
  return null;
}
