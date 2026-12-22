import 'dart:io';

import 'package:defyx_vpn/features/ads/application/ad_director_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/home/application/home_ui_port.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/secret_tap_handler.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/dino/dino_game.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_layout.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/main_screen_startup.dart';
import 'package:defyx_vpn/features/notifications/application/notifications_provider.dart';
import 'package:defyx_vpn/features/home/presentation/notification_presenter.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/tray_connection_toggle.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tile_action.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  bool _showHeaderShadow = false;
  ConnectionStatus? _previousConnectionStatus;
  late MainScreenLogic _logic;
  late MainScreenStartup _startup;
  late final NotificationPresenter _notifications;
  late final Widget _adsWidget;
  late SecretTapHandler _secretTapHandler;
  late final AppLifecycleListener _updateLifecycle;

  DinoGame? _dinoGame;

  @override
  void initState() {
    super.initState();
    _logic = MainScreenLogic(ref);
    _notifications = NotificationPresenter(ref);
    _startup = MainScreenStartup(ref, _logic, _notifications);
    _updateLifecycle = AppLifecycleListener(onResume: _checkForUpdates);
    _secretTapHandler = SecretTapHandler(
      ref.read(homeUiPortProvider).showAppLogs,
    );

    _adsWidget = ref
        .read(homeUiPortProvider)
        .adBox(backgroundColor: const Color(0xFF19312F), cornerRadius: 10.0.r);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startup.run(onChecksDone: _checkInitialConnectionState);
    });
  }

  /// Offers an update when there is one; also each time the app resumes.
  void _checkForUpdates() {
    if (mounted) {
      ref
          .read(homeUiPortProvider)
          .checkForUpdates(
            context,
            _logic.checkForUpdate,
            beforeInstall: _logic.disconnectBeforeUpdate,
          );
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

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionStateProvider);
    final totalSteps = ref.watch(
      flowLineProvider.select((state) => state.totalSteps),
    );

    final shouldShowAd = _shouldShowAd;

    // A notification that arrives with a new flowline shows right away.
    ref.listen(pendingNotificationProvider, (_, _) {
      _notifications.present(context);
    });

    ref.listen<VpnTileAction?>(vpnTileActionProvider, (_, action) {
      if (action != null && _startup.tileActionsReady) {
        _startup.runTileAction();
      }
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
      tone: connectionState.status.backgroundTone,
      child: SafeArea(
        bottom: false,
        child: MainScreenLayout(
          onConnect:
              connectionState.status == ConnectionStatus.loading ||
                  connectionState.status == ConnectionStatus.disconnecting ||
                  connectionState.status == ConnectionStatus.coreDown
              ? () {}
              : _logic.connectOrDisconnect,
          onSecretTap: _handleSecretTap,
          onPingRefresh: _logic.refreshPing,
          dinoGame:
              connectionState.status == ConnectionStatus.noInternet &&
                  !shouldShowAd
              ? (_dinoGame ??= DinoGame())
              : null,
          showAd: shouldShowAd,
          adsWidget: _adsWidget,
          showHeaderShadow: _showHeaderShadow,
          showNextConfig:
              connectionState.status == ConnectionStatus.connected &&
              totalSteps != 1,
          onNextConfig: _logic.nextConfig,
        ),
      ),
    );
  }

  bool get _shouldShowAd =>
      ref.watch(hasActiveAdProvider) && ref.watch(adsAllowedProvider);
}
