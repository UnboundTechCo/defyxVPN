import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/strategies/google/ad_retry_policy.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_display.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_loader.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_preflight.dart';
import 'package:defyx_vpn/features/ads/strategies/google/admob_slots.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps an AdMob ad loaded: one held for the connect tap (or shown after
/// a disconnect), and the next one before a rotation. One load at a time,
/// retried while the tunnel stays down.
class AdMobPreloader {
  AdMobPreloader(this._slots, this._loader, this._display);

  final AdMobSlots _slots;
  final AdMobLoader _loader;
  final AdMobDisplay _display;
  final AdMobRetry retry = AdMobRetry();
  bool _closed = false;
  bool _loadInFlight = false; // one load at a time, whatever triggered it

  /// Stops loading for good (the strategy was disposed).
  void close() {
    _closed = true;
    retry.cancel();
  }

  /// Fetches the next ad shortly before the current one's time is up.
  void loadNextForRotation(Ref ref) {
    if (_closed || _loadInFlight || !_display.canRotate(ref)) return;
    _loadInFlight = true;
    _loader
        .load(ref, forRotation: true, replaced: () => _closed)
        .whenComplete(() => _loadInFlight = false)
        .then((result) {
          if (_closed) return;
          if (result.success && _slots.nextAd != null) {
            ref.read(adsProvider.notifier).setNextAdReady(true);
          } else {
            // The countdown now says it is closing.
            _slots.nextFetchFailed = true;
          }
        });
  }

  /// Makes sure an unseen ad is ready for the next connect tap. Requests
  /// only while the tunnel is down, so with the real IP.
  void preload(Ref ref) {
    if (_closed || _loadInFlight) return;
    if (!adMobTunnelDown(ref.read(connectionStateProvider).status)) return;
    if (_display.isShowing(ref)) return;
    if (_slots.hasFreshUnseenAd) {
      if (_slots.showAfterDisconnect) {
        _display.showHeld(ref, forConnection: false);
      }
      return;
    }
    if (_slots.ad != null) _slots.release(); // seen, or too old to show

    _loadInFlight = true;
    retry.cancel();
    _loader
        .load(ref, replaced: () => _closed)
        .whenComplete(() => _loadInFlight = false)
        .then((result) {
          if (_closed) return;
          if (result.errorCode == AdMobSlots.consentChanged) {
            // Thrown away; load again if the consent allows it now (otherwise
            // the readiness check refuses without a request).
            preload(ref);
            return;
          }
          if (result.success) {
            retry.succeeded();
            final status = ref.read(connectionStateProvider).status;
            // Tapped connect while it loaded: show it now, the tunnel is not up
            // yet (that comes with analyzing/connected). Or it is the ad for
            // after a disconnect.
            if (status == ConnectionStatus.loading) {
              _display.showHeld(ref, forConnection: true);
            } else if (_slots.showAfterDisconnect &&
                status == ConnectionStatus.disconnected) {
              _display.showHeld(ref, forConnection: false);
            }
            return;
          }
          retry.schedule(result, () {
            if (!_closed) preload(ref);
          });
        });
  }
}
