import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_strategy.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Follows the connection and moves the ads with it: the AdMob strategy
/// follows every change, the in-house ad comes on connect and goes when
/// the tunnel is down.
class AdConnectionListener {
  AdConnectionListener({
    required Ref ref,
    required InternalAdStrategy internal,
    required GoogleAdStrategy? google,
    required bool Function() inHouseShowing,
  }) : _ref = ref,
       _internal = internal,
       _google = google,
       _inHouseShowing = inHouseShowing;

  final Ref _ref;
  final InternalAdStrategy _internal;
  final GoogleAdStrategy? _google;
  final bool Function() _inHouseShowing;
  ProviderSubscription<conn.ConnectionState>? _subscription;

  // DXcore is switching method or reconnecting while connected: analyzing
  // right after connected. The tunnel stays up throughout.
  bool _switching = false;
  bool get switching => _switching;

  /// Starts listening, and replays the current state as a change from
  /// disconnected.
  void start() {
    _subscription = _ref.listen(conn.connectionStateProvider, (previous, next) {
      AppLog.debug(
        'Connection changed: ${previous?.status.name ?? "none"} -> ${next.status.name}',
      );
      onChanged(
        previous: previous?.status ?? conn.ConnectionStatus.disconnected,
        current: next.status,
      );
    });

    // Trigger initial state
    final currentState = _ref.read(conn.connectionStateProvider).status;
    onChanged(
      previous: conn.ConnectionStatus.disconnected,
      current: currentState,
    );
  }

  void close() => _subscription?.close();

  @visibleForTesting
  void onChanged({
    required conn.ConnectionStatus previous,
    required conn.ConnectionStatus current,
  }) {
    if (current != conn.ConnectionStatus.analyzing) {
      _switching = false;
    } else if (previous == conn.ConnectionStatus.connected) {
      _switching = true;
    }

    // AdMob users: the AdMob strategy follows every change (shows at the
    // connect tap, loads the next ad once the tunnel is down).
    final google = _google;
    if (google != null) {
      google.onConnectionStateChanged(
        ref: _ref,
        previous: previous,
        current: current,
        hasInitialized: true,
        onRefreshNeeded: () => google.preload(_ref),
      );
    }

    // In-house ads on connect: always where AdMob is off; for AdMob users
    // only as a fallback, when no AdMob ad was shown for this connection
    // (the app reopened while connected - the ad died with the closed app -
    // or none was ready at the tap). One still on screen (after a switch)
    // is kept rather than replaced.
    final inHouseOnConnect = google == null || !google.shownThisConnection;
    if (current == conn.ConnectionStatus.connected &&
        previous != conn.ConnectionStatus.connected &&
        inHouseOnConnect &&
        !_inHouseShowing()) {
      _internal.onConnectionStateChanged(
        ref: _ref,
        previous: previous,
        current: current,
        hasInitialized: true,
        onRefreshNeeded: () => _internal.loadAd(ref: _ref),
      );
    }

    // The tunnel is down: the in-house ad goes, whatever came before
    // (a disconnect passes through disconnecting first).
    if (current != previous &&
        (current == conn.ConnectionStatus.disconnected ||
            current == conn.ConnectionStatus.error) &&
        _inHouseShowing()) {
      final ads = _ref.read(adsProvider.notifier);
      ads.stopCountdownTimer();
      ads.clearCustomAdData();
    }
  }
}
