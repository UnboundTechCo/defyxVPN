import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/ad_connection_listener.dart';
import 'package:defyx_vpn/features/ads/application/ad_environment_notifier.dart';
import 'package:defyx_vpn/features/ads/application/ad_strategy_selector.dart'
    as selector;
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/domain/ad_environment.dart';
import 'package:defyx_vpn/features/ads/strategies/ad_loading_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_strategy.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Owns the in-house and AdMob strategies and picks the active one from
/// the connection state ([selector.selectAdSlot]); [AdConnectionListener]
/// moves the ads along with the connection.
class AdStrategyManager {
  final Ref _ref;
  final InternalAdStrategy _internalStrategy;
  final GoogleAdStrategy? _googleStrategy; // null for Iranian/desktop users
  final bool _hasGoogleStrategy;
  late final AdConnectionListener _connection = AdConnectionListener(
    ref: _ref,
    internal: _internalStrategy,
    google: _googleStrategy,
    inHouseShowing: () => _inHouseAdShowing,
  );
  ProviderSubscription<AsyncValue<AdEnvironment>>? _environmentSubscription;

  // The ad environment changed (the provider then builds a new manager) or
  // this one was disposed. `_ref` is outdated then: reading through it
  // fails Riverpod's check.
  bool _replaced = false;

  bool get _inHouseAdShowing {
    final url = _ref.read(adsProvider).customImageUrl;
    return url != null && url.isNotEmpty;
  }

  AdStrategyManager._({
    required Ref ref,
    required InternalAdStrategy internalStrategy,
    required GoogleAdStrategy? googleStrategy,
  }) : _ref = ref,
       _internalStrategy = internalStrategy,
       _googleStrategy = googleStrategy,
       _hasGoogleStrategy = googleStrategy != null;

  /// Creates the strategies (AdMob only where [environment] runs it) and
  /// starts following the connection.
  factory AdStrategyManager.create({
    required Ref ref,
    required AdEnvironment environment,
    Color backgroundColor = const Color(0xFF19312F),
    double cornerRadius = 10.0,
  }) {
    final manager = AdStrategyManager._(
      ref: ref,
      internalStrategy: InternalAdStrategy(
        backgroundColor: backgroundColor,
        cornerRadius: cornerRadius,
      ),
      googleStrategy: environment.shouldInitializeAdMob
          ? GoogleAdStrategy(
              backgroundColor: backgroundColor,
              cornerRadius: cornerRadius,
            )
          : null,
    );
    manager._connection.start();
    return manager;
  }

  /// Get active strategy based on connection state
  /// Returns null if no ad should be shown
  AdLoadingStrategy? getActiveStrategy(conn.ConnectionStatus connectionState) {
    final slot = selector.selectAdSlot(
      status: connectionState,
      switching: _connection.switching,
      inHouseShowing: () => _inHouseAdShowing,
      hasGoogle: _hasGoogleStrategy,
      googleShowing: _googleStrategy?.isShowingAd ?? false,
    );
    return switch (slot) {
      selector.AdSlot.none => null,
      selector.AdSlot.google => _googleStrategy,
      selector.AdSlot.inHouse => _internalStrategy,
    };
  }

  /// Initialize both strategies
  ///
  /// Runs in the provider's build. The setup stays synchronous: after an
  /// await the environment may have changed already, and `_ref` with it.
  void initialize() {
    _environmentSubscription = _ref.listen(
      adEnvironmentProvider,
      (_, _) => _replaced = true,
    );
    _internalStrategy.initialize(_ref);
    _googleStrategy?.initialize(_ref);

    // Start-up: AdMob users get an ad loaded (not shown) for the connect
    // tap, if the tunnel is down. (Already connected: the listener's replay
    // of the starting state brings the in-house ad.) After the build, as it
    // can change the ads state, and only if this manager is still current.
    if (_hasGoogleStrategy) {
      Future.microtask(() {
        if (!_replaced) _googleStrategy!.preload(_ref);
      });
    }
  }

  /// A connected user back in the app gets an in-house ad at most this
  /// often, counted from the last ad of either kind.
  static const returnAdInterval = selector.returnAdInterval;
  bool _returnAdLoading = false;

  /// The user came back to the app (it was in the background) and has the
  /// main screen in view. While connected AdMob makes no requests (the real
  /// IP), so an in-house ad shows instead, at most every
  /// [returnAdInterval]. The box sits under the shield and covers nothing.
  void onAppReturned() {
    if (_returnAdLoading) return;
    final due = returnAdDue(
      adsAllowed: _ref.read(adsAllowedProvider),
      status: _ref.read(conn.connectionStateProvider).status,
      adOnScreen:
          _ref.read(adsProvider).showCountdown ||
          _inHouseAdShowing ||
          (_googleStrategy?.isShowingAd ?? false),
      lastAdShownAt: _ref.read(adsProvider.notifier).lastAdShownAt,
      now: DateTime.now(),
    );
    if (!due) return;
    AppLog.debug('Back in the app while connected - showing an in-house ad');
    _returnAdLoading = true;
    _internalStrategy
        .showOnReturn(_ref)
        .whenComplete(() => _returnAdLoading = false);
  }

  /// See [selector.returnAdDue].
  @visibleForTesting
  static bool returnAdDue({
    required bool adsAllowed,
    required conn.ConnectionStatus status,
    required bool adOnScreen,
    required DateTime? lastAdShownAt,
    required DateTime now,
  }) => selector.returnAdDue(
    adsAllowed: adsAllowed,
    status: status,
    adOnScreen: adOnScreen,
    lastAdShownAt: lastAdShownAt,
    now: now,
  );

  /// The consent the AdMob ads were requested with no longer holds: drop
  /// them, shown or held.
  void dropGoogleAds() => _googleStrategy?.dropAds(_ref);

  /// Makes sure an AdMob ad is loaded for the next connect tap (after
  /// consent completes, when ads become allowed, or when the user comes back
  /// to the main screen). Loads only while the tunnel is down.
  void preloadGoogleAd() {
    if (!_hasGoogleStrategy) return;
    _googleStrategy!.preload(_ref);
  }

  /// Dispose strategies and subscriptions
  void dispose() {
    AppLog.debug('AdStrategyManager - Disposing');
    _replaced = true;
    _environmentSubscription?.close();
    _connection.close();
    _internalStrategy.dispose();
    _googleStrategy?.dispose();
    AppLog.debug('AdStrategyManager - Disposed');
  }

  InternalAdStrategy get internalStrategy => _internalStrategy;
  GoogleAdStrategy? get googleStrategy => _googleStrategy;
  bool get hasGoogleStrategy => _hasGoogleStrategy;
}
