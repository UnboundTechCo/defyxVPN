import 'dart:io';

import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/features/ads/application/ad_readiness_coordinator.dart';
import 'package:defyx_vpn/features/home/application/home_ui_port.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/features/home/presentation/notification_presenter.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tile_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the main screen does once it is first shown: check the desktop
/// gateway, reconnect, ask for privacy consent, run a pending tile tap,
/// auto-connect on desktop, show team notifications and look for updates.
class MainScreenStartup {
  MainScreenStartup(this._ref, this._logic, this._notifications);

  static bool _gatewayVerified = false;

  final WidgetRef _ref;
  final MainScreenLogic _logic;
  final NotificationPresenter _notifications;

  /// Set once the start-up checks ran: tile taps wait for them.
  bool tileActionsReady = false;

  /// Runs the start-up steps; [onChecksDone] runs once tile taps are
  /// allowed, before auto-connect and the update check.
  Future<void> run({required VoidCallback onChecksDone}) async {
    final context = _ref.context;
    // On Windows, verify the DXcore gateway before doing anything else.
    if ((Platform.isWindows || Platform.isLinux) && !_gatewayVerified) {
      _gatewayVerified = true;
      final gatewayOk = await VpnPorts.permission.verifyGateway();
      if (!context.mounted) return;
      if (!gatewayOk) {
        _ref.read(connectionStateProvider.notifier).setCoreDown();
        return;
      }
    }

    _logic.checkAndReconnect();

    // Check if privacy notice should be shown using coordinator
    final adReadiness = _ref.read(adReadinessCoordinatorProvider);
    var askedPrivacy = false;
    if (adReadiness.canShowPrivacyDialog) {
      askedPrivacy = true;
      _showPrivacyNoticeDialog();
    } else if ((TelemetryConsent.asksConsent && !TelemetryConsent.isDecided) ||
        !await PrivacyNoticeDialog.hasAcceptedCurrent()) {
      // Users who accepted an earlier notice: in the EU, EEA, UK and
      // Switzerland they must answer before anything is shared, or the
      // notice has said something new since (PrivacyNoticeDialog.version).
      if (!context.mounted) return;
      askedPrivacy = true;
      PrivacyNoticeDialog.show(
        context,
        () async => true,
        mentionVpnProfile: false,
      );
    }

    // A tile tap while the privacy notice waits for an answer is dropped:
    // nothing connects before it is answered.
    tileActionsReady = true;
    if (askedPrivacy) {
      _ref.read(vpnTileActionProvider.notifier).state = null;
    } else {
      runTileAction();
    }

    onChecksDone();

    // Not over the privacy notice: they then wait for the next start.
    if (!askedPrivacy && context.mounted) _notifications.start(context);

    if (!(Platform.isAndroid || Platform.isIOS)) {
      await _logic.triggerAutoConnectIfEnabled();
    }
    if (context.mounted) {
      _ref
          .read(homeUiPortProvider)
          .checkForUpdates(context, _logic.checkForUpdate);
    }
  }

  /// Carries out a tap on the tile (VpnTile) as a tap on the connect button
  /// would, if the VPN is still as the tile saw it. iOS's control shows the
  /// VPN on from the moment the tunnel starts, while a method is still found.
  void runTileAction() {
    final action = _ref.read(vpnTileActionProvider);
    if (action == null) return;
    _ref.read(vpnTileActionProvider.notifier).state = null;

    final status = _ref.read(connectionStateProvider).status;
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

  void _showPrivacyNoticeDialog() {
    PrivacyNoticeDialog.show(_ref.context, () async {
      if (_ref.context.mounted) {
        // 1. Prepare VPN profile
        final vpnBridge = VpnPorts.permission;
        final result = await vpnBridge.prepareVpn();

        if (result && _ref.context.mounted) {
          // 2. Initialize VPN
          final vpn = VPN(ProviderScope.containerOf(_ref.context));
          await vpn.initVPN();

          // 3. Save settings
          await _ref.read(settingsProvider.notifier).saveState();

          // 4. Mark privacy accepted in coordinator (replaces old scattered state)
          await _ref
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
}
