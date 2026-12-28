import 'dart:async';

import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_position_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_connection_quality.dart';
import 'package:defyx_vpn/features/vpn/application/core_network_status.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_connection_flow.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_telemetry.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/domain/config_position.dart';

/// Acts on each line of the core's progress events ("Data: ...").
class VpnEventHandler {
  VpnEventHandler(this._vpn, this._flow, this._tunnels, this._telemetry);

  final VpnContext _vpn;
  final VpnConnectionFlow _flow;
  final VpnTunnelManager _tunnels;
  final VpnTelemetry _telemetry;
  final _tokenExpiry = TokenExpiryDebounce();

  /// The label of the method or country the core tries, or connected with.
  String _tried = '';

  /// Acts on [msg]; done once every step it started has finished.
  Future<void> handle(String msg) async {
    final loggerNotifier = _vpn.logger;
    final groupNotifier = _vpn.read(groupStateProvider.notifier);
    final connectionStateIsError = _vpn.status == ConnectionStatus.error;

    if (msg.startsWith("Data: Config index: ")) {
      final configIndex = msg.replaceAll("Data: Config index: ", "");
      final step = int.parse(configIndex);
      _vpn.setConnectionStep(step);
      loggerNotifier.setConnecting();

      if (step > 1) {
        _vpn.alertService.heartbeat();
      }
    }

    final networkStatus = CoreNetworkStatus.fromMessage(msg);
    if (networkStatus != null) {
      _vpn.read(coreNetworkStatusProvider.notifier).state = networkStatus;
      return;
    }

    if (_noteQuality(msg)) return;

    if (msg.startsWith("Data: Firebase ")) {
      final message = msg.replaceAll("Data: Firebase ", "");
      return _telemetry.sendCoreFirebaseMessage(message);
    }

    if (msg.startsWith("Data: VPN connected")) {
      await _flow.onConnected();
    }
    if (msg.startsWith("Data: VPN failed")) {
      await _flow.onConnectFailed();
    }
    if (msg.startsWith("Data: VPN cancelled")) {
      _vpn.logAttemptFailed('cancelled');
      await _tunnels.closeTunnel(keepConnectionStatus: connectionStateIsError);
    }
    if (msg.startsWith("Data: VPN group failed")) {
      loggerNotifier.setSwitchingMethod();
      _vpn.settings.noteFailed(_tried);
    }
    if (msg.startsWith("Data: VPN stopped")) {
      await _tunnels.onProxyStopped(
        keepConnectionStatus: connectionStateIsError,
      );
    }
    if (msg.startsWith("Data: VPN connecting")) {
      await _flow.onLoading();
    }
    if (msg.startsWith("Data: Config label: ")) {
      _tried = msg.replaceAll("Data: Config label: ", "");
      _vpn.bridge.setConnectionMethod(_tried);
      groupNotifier.setGroupName(_tried);
    }

    _notePosition(msg);

    if (msg.startsWith("Data: Best methods: ")) {
      final best = msg.replaceAll("Data: Best methods: ", "");
      _vpn.settings.noteBestMethods(best.split(","));
    }

    if (msg.startsWith("Data: Config Numbers: ")) {
      final configIndex = msg.replaceAll("Data: Config Numbers: ", "");
      _vpn.setConnectionTotalSteps(int.parse(configIndex));
    }

    if (msg.startsWith("Data: Token expired")) {
      await _onTokenExpired();
    }

    if (msg.contains("VPN Service Destroyed")) {
      await _tunnels.onTunnelClosed();
    }
  }

  /// Keeps what the core found of the connection in use; true when [msg]
  /// said nothing else. A new connection, or another config, isn't known.
  bool _noteQuality(String msg) {
    final quality = CoreConnectionQuality.fromMessage(msg);
    final notifier = _vpn.read(coreConnectionQualityProvider.notifier);
    if (quality != null) {
      notifier.state = quality;
      return true;
    }
    if (CoreConnectionQuality.startsAnew(msg)) {
      notifier.state = CoreConnectionQuality.unknown;
    }
    return false;
  }

  /// Keeps the core's "Config item" and "Config history" reports, each
  /// leaving what the other said.
  void _notePosition(String msg) {
    final notifier = _vpn.read(configPositionProvider.notifier);
    final position = ConfigPosition.parse(msg);
    if (position != null) {
      notifier.state = notifier.state.copyWith(
        item: position.item,
        items: position.items,
      );
    }
    final back = ConfigPosition.parseBack(msg);
    if (back != null) notifier.state = notifier.state.copyWith(back: back);
  }

  Future<void> _onTokenExpired() async {
    if (!_tokenExpiry.shouldHandle(DateTime.now())) return;
    _vpn.crashReportingService.recordError(
      'Token expired signal received from native VPN engine',
      null,
      reason: 'TokenExpiredSignal',
    );
    // A short-lived token is refreshed; only an older one signs out here.
    await _vpn.read(authProvider.notifier).tokenRejected();
    unawaited(
      _vpn
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true),
    );
  }
}
