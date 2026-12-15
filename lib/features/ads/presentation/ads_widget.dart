/// Unified Ads Widget - Strategy Pattern Implementation (Refactored)
///
/// This widget is a simple renderer that delegates strategy selection to AdStrategyManager.
///
/// **Architecture (Proper Strategy Pattern):**
/// - AdStrategyManager: Owns strategies, decides which is active, handles transitions
/// - AdsWidget:Uses AdStrategyManager to get active strategy and render it
/// - Strategies: Handle ad loading and rendering for their specific case
///
/// **Separation of Concerns:**
/// - Business Logic -> AdStrategyManager (which strategy when)
/// - Rendering -> AdsWidget (show active strategy)
/// - Ad Loading -> Strategies (how to load and display)
///
/// **Responsibilities:**
/// - AdStrategyManager: Strategy selection, lifecycle, transitions
/// - AdsWidget (this file): Render active strategy, manage widget lifecycle
/// - GoogleAdStrategy: Load and render AdMob ads
/// - InternalAdStrategy: Load and render internal ads
/// - MainScreen: Controls when to show/hide ads widget
///
/// **UI Features:**
/// - "ADVERTISEMENT" label and countdown: in a strip above AdMob ads (nothing
///   may cover them), in the bottom corners of in-house ads (whose top edge
///   holds the "tap to learn more" cue)
/// - Countdown: 30s per AdMob ad, 25s per in-house ad, paused while unseen
/// - Ad carousel rotation with fade transitions (300ms)
/// - Automatic hiding when countdown expires
/// - Smooth fade animations (300ms)
///
library;

import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/ads/application/ads_notifier.dart';
import 'package:defyx_vpn/features/ads/presentation/ad_frames.dart';
import 'package:defyx_vpn/features/ads/presentation/app_return_tracker.dart';
import 'package:defyx_vpn/features/ads/presentation/countdown_label.dart';
import 'package:defyx_vpn/features/ads/strategies/google/google_ad_strategy.dart';
import 'package:defyx_vpn/features/ads/strategies/internal/internal_ad_strategy.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as conn;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:defyx_vpn/features/ads/presentation/app_return_tracker.dart';
export 'package:defyx_vpn/features/ads/presentation/countdown_label.dart';

/// Main ads widget - uses Strategy Pattern for ad loading
class AdsWidget extends ConsumerStatefulWidget {
  final Color backgroundColor;
  final double cornerRadius;

  const AdsWidget({
    super.key,
    this.backgroundColor = Colors.white,
    this.cornerRadius = 10.0,
  });

  @override
  ConsumerState<AdsWidget> createState() => _AdsWidgetState();
}

/// Widget state - pure renderer, gets manager from provider
class _AdsWidgetState extends ConsumerState<AdsWidget> {
  late final AdsNotifier _ads;
  late final AppLifecycleListener _lifecycle;
  bool _onScreen = false;
  bool _foreground = true;
  final _returns = AppReturnTracker();

  @override
  void initState() {
    super.initState();
    // The countdown runs only while this box can be seen.
    _ads = ref.read(adsProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final foreground = state == AppLifecycleState.resumed;
        _foreground = foreground;
        _ads.setAppInForeground(foreground);
        _returns.onLifecycleChange(state);
        if (foreground && _onScreen) _preloadForNextConnect();
        _checkReturn();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // False while another page covers the main screen.
    final onScreen = TickerMode.valuesOf(context).enabled;
    _ads.setAdOnScreen(onScreen);
    if (onScreen && !_onScreen) _preloadForNextConnect();
    _onScreen = onScreen;
    _checkReturn();
  }

  /// Back in the app with the main screen in view: the manager may show an
  /// in-house ad (connected users; capped).
  void _checkReturn() {
    if (!_returns.takeReturn(foreground: _foreground, onScreen: _onScreen)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(adStrategyManagerProvider)?.onAppReturned();
    });
  }

  /// The main screen is in view again (or the app back in the foreground):
  /// make sure an AdMob ad is ready for the next connect tap.
  void _preloadForNextConnect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(adStrategyManagerProvider)?.preloadGoogleAd();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _ads.setAdOnScreen(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get manager from provider
    final manager = ref.watch(adStrategyManagerProvider);
    final adsState = ref.watch(adsProvider);
    final connectionState = ref.watch(conn.connectionStateProvider).status;
    // Premium users (or status not known yet): no ads at all.
    if (!ref.watch(adsAllowedProvider)) {
      return const SizedBox.shrink();
    }

    // Safety check: Hide if loading failed
    if (adsState.adLoadFailed) {
      return const SizedBox.shrink();
    }

    // Wait for manager to initialize
    if (manager == null) {
      return const SizedBox.shrink();
    }

    // Ask manager which strategy is active - business logic lives there
    final activeStrategy = manager.getActiveStrategy(connectionState);

    // If no active strategy, hide widget
    if (activeStrategy == null) {
      return const SizedBox.shrink();
    }

    final radius = Radius.circular(widget.cornerRadius);
    final box = BoxDecoration(
      color: widget.backgroundColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.all(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
    );
    Widget content(BorderRadius clip) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: ClipRRect(
        key: ValueKey('ad_rotation_${adsState.rotationCount}'),
        borderRadius: clip,
        child: activeStrategy.buildAdWidget(
          context: context,
          state: adsState,
          cornerRadius: widget.cornerRadius,
        ),
      ),
    );
    final countdownText = countdownLabel(
      adsState,
      nextAdExpected:
          activeStrategy is GoogleAdStrategy && activeStrategy.nextAdExpected,
    );

    // Size is constrained by parent (main_screen.dart: 280.h x 336.w)
    final frame = activeStrategy is InternalAdStrategy
        ? InHouseAdFrame.new
        : AdMobAdFrame.new;
    return frame(
      decoration: box,
      radius: radius,
      countdownText: countdownText,
      showCountdown: adsState.showCountdown,
      content: content,
    );
  }
}
