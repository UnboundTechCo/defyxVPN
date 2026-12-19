import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/app/ad_director_provider.dart';
import 'package:defyx_vpn/modules/core/vpn.dart';
import 'package:defyx_vpn/modules/core/vpn_bridge.dart';
import 'package:defyx_vpn/modules/core/desktop_platform_handler.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/update_dialog_handler.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/secret_tap_handler.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/privacy_notice_dialog.dart';
import 'package:defyx_vpn/modules/main/application/main_screen_provider.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/connection_button.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/ads_widget.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/dino.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/next_config_slider.dart';
import 'package:defyx_vpn/modules/settings/providers/settings_provider.dart';
import 'package:defyx_vpn/shared/providers/premium_provider.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/navbar/defyx_navbar.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/header_section.dart';
import 'package:defyx_vpn/modules/main/presentation/widgets/tips_widget.dart';
import 'package:defyx_vpn/shared/providers/connection_state_provider.dart';
import 'package:defyx_vpn/shared/providers/flow_line_provider.dart';
import 'package:defyx_vpn/shared/providers/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/shared/services/animation_service.dart';
import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:defyx_vpn/shared/services/vpn_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  static bool _gatewayVerified = false;

  final AnimationService _animationService = AnimationService();
  bool _showHeaderShadow = false;
  ConnectionStatus? _previousConnectionStatus;
  // Set once the start-up checks ran: tile taps wait for them.
  bool _tileActionsReady = false;
  late MainScreenLogic _logic;
  late final AdsWidget _adsWidget;
  late SecretTapHandler _secretTapHandler;
  late final AppLifecycleListener _updateLifecycle;

  DinoGame? _dinoGame;

  @override
  void initState() {
    super.initState();
    _logic = MainScreenLogic(ref);
    _secretTapHandler = SecretTapHandler();
    _updateLifecycle = AppLifecycleListener(onResume: _checkForUpdates);

    _adsWidget = AdsWidget(
      backgroundColor: const Color(0xFF19312F),
      cornerRadius: 10.0.r,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await _startUp();
      } finally {
        // Windows: a window hidden in the tray stops drawing only from now
        // on, since start-up (auto-connect included) needs frames.
        if (Platform.isWindows) unawaited(VpnBridge().startupDone());
      }
    });
  }

  Future<void> _startUp() async {
    // On Windows, verify the DXcore gateway before doing anything else.
    if ((Platform.isWindows || Platform.isLinux) && !_gatewayVerified) {
      _gatewayVerified = true;
      final gatewayOk = await VpnBridge().verifyGateway();
      if (!mounted) return;
      if (!gatewayOk) {
        ref.read(connectionStateProvider.notifier).setCoreDown();
        return;
      }
    }

    _logic.checkAndReconnect();

    // Check if privacy notice should be shown using coordinator
    final adReadiness = ref.read(adReadinessCoordinatorProvider);
    var askedPrivacy = false;
    if (adReadiness.canShowPrivacyDialog) {
      askedPrivacy = true;
      _showPrivacyNoticeDialog();
    } else if ((TelemetryConsent.asksConsent && !TelemetryConsent.isDecided) ||
        !await PrivacyNoticeDialog.hasAcceptedCurrent()) {
      // Users who accepted an earlier notice: in the EU, EEA, UK and
      // Switzerland they must answer before anything is shared, or the
      // notice has said something new since (PrivacyNoticeDialog.version).
      if (!mounted) return;
      askedPrivacy = true;
      PrivacyNoticeDialog.show(
        context,
        () async => true,
        mentionVpnProfile: false,
      );
    }

    // A tile tap while the privacy notice waits for an answer is dropped:
    // nothing connects before it is answered.
    _tileActionsReady = true;
    if (askedPrivacy) {
      ref.read(vpnTileActionProvider.notifier).state = null;
    } else {
      _runTileAction();
    }

    _checkInitialConnectionState();

    if (!(Platform.isAndroid || Platform.isIOS)) {
      await _logic.triggerAutoConnectIfEnabled();
    }
    _checkForUpdates();
  }

  void _checkForUpdates() {
    if (mounted) {
      UpdateDialogHandler.checkAndShowUpdates(context, _logic.checkForUpdate);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final connectionState = ref.read(connectionStateProvider);
    if (_previousConnectionStatus != connectionState.status) {
      _previousConnectionStatus = connectionState.status;
      _handleConnectionStateChange(connectionState.status);
    }
  }

  @override
  void dispose() {
    _updateLifecycle.dispose();
    if (_dinoGame != null) {
      _dinoGame!.pauseEngine();
      _dinoGame!.onRemove();
      _dinoGame = null;
    }
    super.dispose();
  }

  // The page used to scroll down on connect (pushing the title up) and back
  // up afterwards. The ad box now has a fixed place under the shield, so the
  // page never moves.
  void _handleConnectionStateChange(ConnectionStatus status) {
    // CRITICAL FIX: Check if widget is still mounted before setState
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      final newShadowState = status == ConnectionStatus.connected;
      if (_showHeaderShadow != newShadowState) {
        setState(() {
          _showHeaderShadow = newShadowState;
        });
      }
    });
  }

  // Carries out a tap on the tile (VpnTile) as a tap on the connect button
  // would, if the VPN is still as the tile saw it. iOS's control shows the
  // VPN on from the moment the tunnel starts, while a method is still found.
  void _runTileAction() {
    final action = ref.read(vpnTileActionProvider);
    if (action == null) return;
    ref.read(vpnTileActionProvider.notifier).state = null;

    final status = ref.read(connectionStateProvider).status;
    final stillAsSeen = switch (action) {
      VpnTileAction.connect =>
        status == ConnectionStatus.disconnected ||
            status == ConnectionStatus.error ||
            status == ConnectionStatus.noInternet,
      VpnTileAction.disconnect =>
        status == ConnectionStatus.connected ||
            status == ConnectionStatus.analyzing,
    };
    if (stillAsSeen) _logic.connectOrDisconnect();
  }

  void _checkInitialConnectionState() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;

      final connectionState = ref.read(connectionStateProvider);
      _previousConnectionStatus = connectionState.status;

      final newShadowState =
          connectionState.status == ConnectionStatus.connected;
      if (_showHeaderShadow != newShadowState) {
        setState(() {
          _showHeaderShadow = newShadowState;
        });
      }
    });
  }

  void _handleSecretTap() {
    _secretTapHandler.handleSecretTap(context);
  }

  void _showPrivacyNoticeDialog() {
    PrivacyNoticeDialog.show(context, () async {
      if (ref.context.mounted) {
        // 1. Prepare VPN profile
        final vpnBridge = VpnBridge();
        final result = await vpnBridge.prepareVpn();

        if (result && ref.context.mounted) {
          // 2. Initialize VPN
          final vpn = VPN(ProviderScope.containerOf(ref.context));
          await vpn.initVPN();

          // 3. Save settings
          await ref.read(settingsProvider.notifier).saveState();

          // 4. Mark privacy accepted in coordinator (replaces old scattered state)
          await ref
              .read(adReadinessCoordinatorProvider.notifier)
              .markPrivacyAccepted();

          if (!(Platform.isAndroid || Platform.isIOS)) {
            await _logic.triggerAutoConnectIfEnabled();
          }
          return true;
        }
      }
      return false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionStateProvider);
    final hasActiveAd = ref.watch(hasActiveAdProvider);
    final showTips =
        connectionState.status == ConnectionStatus.disconnected && !hasActiveAd;
    final totalSteps = ref.watch(
      flowLineProvider.select((state) => state.totalSteps),
    );
    final showNextConfig =
        connectionState.status == ConnectionStatus.connected && totalSteps != 1;

    final connectionButtonTop = 130.h;
    final adBox = _adBoxGeometry(
      context,
      shieldTip: connectionButtonTop + ConnectionButton.shieldBottom,
    );

    ref.listen<VpnTileAction?>(vpnTileActionProvider, (_, action) {
      if (action != null && _tileActionsReady) _runTileAction();
    });

    if (!(Platform.isAndroid || Platform.isIOS)) {
      ref.listen<int>(trayConnectionToggleTriggerProvider, (previous, next) {
        if (previous != next && next > 0) {
          _logic.connectOrDisconnect();
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _previousConnectionStatus != connectionState.status) {
        _previousConnectionStatus = connectionState.status;
        _handleConnectionStateChange(connectionState.status);
      }
    });

    return MainScreenBackground(
      connectionStatus: connectionState.status,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          // Full height, so the tips card below is placed from the bottom of
          // the screen rather than from the end of the page content.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 393.w,
              minHeight: double.infinity,
            ),
            child: Stack(
              children: [
                // Never scrolls; it only keeps tall content on short screens
                // from overflowing.
                SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: connectionButtonTop,
                          child: ConnectionButton(
                            onTap:
                                connectionState.status ==
                                        ConnectionStatus.loading ||
                                    connectionState.status ==
                                        ConnectionStatus.disconnecting ||
                                    connectionState.status ==
                                        ConnectionStatus.coreDown
                                ? () {}
                                : _logic.connectOrDisconnect,
                          ),
                        ),
                        // Tall enough to hold the ad box, so the Stack does not
                        // clip it or swallow its taps.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: adBox.top + adBox.height,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 45.h),
                              HeaderSection(
                                onSecretTap: _handleSecretTap,
                                onPingRefresh: _logic.refreshPing,
                              ),
                              SizedBox(height: 50.h),
                              SizedBox(height: 0.16.sh),
                              _buildContentSection(connectionState.status),
                              SizedBox(height: 0.15.sh),
                            ],
                          ),
                        ),
                        Positioned(
                          top: adBox.top,
                          child: _buildAdBox(adBox.height),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: _animationService.adjustDuration(
                        const Duration(milliseconds: 300),
                      ),
                      opacity: _showHeaderShadow ? 1.0 : 0.0,
                      child: Container(
                        height: 150.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.7),
                              Colors.black.withValues(alpha: 0.0),
                            ],
                            stops: const [0.0, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Sits a fixed gap above the nav bar on every device.
                if (showTips)
                  Positioned(
                    left: 24.w,
                    right: 24.w,
                    bottom: DefyxNavBar.coveredHeight(context) + 15.h,
                    child: const TipsSlider(),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: DefyxNavBar.coveredHeight(context) + _nextConfigGap,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: _animationService.adjustDuration(
                        const Duration(milliseconds: 300),
                      ),
                      child: showNextConfig
                          ? NextConfigSlider(
                              key: const ValueKey('nextConfig'),
                              onNext: _logic.nextConfig,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Where the ad box goes, in the coordinates of the page under the status
  /// bar.
  ///
  /// It hangs just below the shield, at the same spot in every state, so the
  /// page never has to move. (It used to follow the header, which grows by
  /// the flag/ping row once connected, and the page scrolled to keep it
  /// above the nav bar.) On short screens it shrinks, and only past that
  /// rises, to stay clear of the nav bar.
  ({double top, double height}) _adBoxGeometry(
    BuildContext context, {
    required double shieldTip,
  }) {
    final preferredTop = shieldTip + 8.h;
    final bottomLimit =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        DefyxNavBar.coveredHeight(context) -
        NextConfigSlider.height -
        2 * _nextConfigGap;
    final fullHeight = 280.h;
    // Shrink first: the AdMob card appears just as the user taps the shield
    // (to connect), so it shouldn't sit over the shield. The AdMob card
    // (DefyxNativeAdFactory, Android and iOS) and the in-house pictures fit
    // any height.
    final height = (bottomLimit - preferredTop).clamp(200.h, fullHeight);
    // Rise to clear the nav bar, but never over more than the bottom quarter
    // of the shield.
    final top = (bottomLimit - height).clamp(
      shieldTip - ConnectionButton.shieldSize / 4,
      preferredTop,
    );
    return (top: top, height: height);
  }

  double get _nextConfigGap => 12.h;

  bool get _shouldShowAd =>
      ref.watch(hasActiveAdProvider) && ref.watch(adsAllowedProvider);

  /// What sits under the header when no ad is showing (the dino game while
  /// offline).
  Widget _buildContentSection(ConnectionStatus status) {
    if (status != ConnectionStatus.noInternet || _shouldShowAd) {
      return const SizedBox.shrink();
    }
    _dinoGame ??= DinoGame();
    return SizedBox(
      height: 200.h,
      // The game is touch-only. Flame's GameWidget would otherwise grab
      // focus and swallow every key (D-pad and Back included).
      child: ExcludeFocus(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: GameWidget(game: _dinoGame!, autofocus: false),
        ),
      ),
    );
  }

  Widget _buildAdBox(double height) {
    final shouldShowAd = _shouldShowAd;

    // CRITICAL: Keep AdsWidget in ONE position in the tree to prevent
    // dispose/recreate cycles; visibility fades with AnimatedOpacity.
    // Ads are kept out of D-pad focus: the ad is a platform view that would
    // be an invisible focus stop for remote users.
    return ExcludeFocus(
      child: AnimatedOpacity(
        duration: _animationService.adjustDuration(
          const Duration(milliseconds: 300),
        ),
        opacity: shouldShowAd ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !shouldShowAd, // Prevent touch events when hidden
          child: SizedBox(
            height: height,
            width: 336.w,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF19312F),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: _adsWidget, // Always same widget instance, same position
            ),
          ),
        ),
      ),
    );
  }
}
