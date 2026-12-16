import 'dart:async';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_reader.dart';
import 'package:defyx_vpn/features/vpn/application/connect_attempt.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/last_failure_provider.dart';
import 'package:defyx_vpn/features/vpn/application/private_dns_notice.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';

/// Connecting: checks, permission and the core start, then the core's
/// "connecting", "connected" and "failed" reports.
class VpnConnectionFlow {
  VpnConnectionFlow(this._vpn, this._tunnels);

  final VpnContext _vpn;
  final VpnTunnelManager _tunnels;

  Future<void> connect() async {
    final connectionNotifier = _vpn.connection;
    final loggerNotifier = _vpn.logger;
    final settings = _vpn.settings;

    _vpn.setConnectionStep(1);

    connectionNotifier.setLoading();
    loggerNotifier.setLoading();

    _vpn.alertService.heartbeat();

    final networkIsConnected = await _vpn.networkStatus.checkConnectivity();
    if (!networkIsConnected) {
      connectionNotifier.setNoInternet();
      _vpn.alertService.error();

      // Report network connectivity failure
      _vpn.crashReportingService.recordVpnError(
        Exception('Network not connected'),
        StackTrace.current,
        vpnState: 'connecting',
        connectionMethod: settings.getPattern(),
      );
      return;
    }

    final isAccepted = await _tunnels.grantVpnPermission();
    if (!isAccepted!) {
      connectionNotifier.setDisconnected();

      // Report VPN permission denial
      _vpn.crashReportingService.recordVpnError(
        Exception('VPN permission denied'),
        StackTrace.current,
        vpnState: 'permission_required',
      );
      return;
    }

    await _start();
  }

  Future<void> _start() async {
    final flowLineStorage =
        await _vpn.read(secureStorageProvider).read('flowLine') ?? "";
    final pattern = await _triedFirst(_vpn.settings.getPattern());

    final isDeep = _vpn.settings.isDeepScanEnabled();
    final healthCheckEnabled = _vpn.settings.isHealthCheckEnabled();
    // An attempt still open here was never ended; end it before starting
    // the next, so each attempt keeps exactly one outcome.
    _vpn.logAttemptFailed('superseded');
    _vpn.attempt.start(ConnectAttempt.attempt);
    _vpn.networkMemory.attemptStarted();
    _vpn.analyticsService.logVpnConnectAttempt(_vpn.connectionMethod());

    try {
      await _vpn.bridge.startVPN(
        flowLineStorage,
        pattern,
        isDeep,
        healthCheckEnabled,
      );
      final status = _vpn.status;
      if (status != ConnectionStatus.connected &&
          status != ConnectionStatus.error) {
        _vpn.connection.setAnalyzing();
      }
    } catch (e, stack) {
      // Report VPN start error
      _vpn.crashReportingService.recordVpnError(
        e,
        stack,
        vpnState: 'starting',
        connectionMethod: pattern.isEmpty ? 'auto' : pattern,
      );

      _vpn.connection.setError();
      _vpn.alertService.error();
      _vpn.log.addLog('[ERROR] Failed to start VPN: $e');
      _vpn.logAttemptFailed('start_error');
    }
  }

  /// [pattern] with the method that worked on this network first, when the
  /// flowline settings turn that on (R4).
  Future<String> _triedFirst(String pattern) async {
    final flowline = await readSavedFlowlineSettings(
      _vpn.read(secureStorageProvider),
    );
    if (flowline?.networkMemory != true) return pattern;
    final ordered = await _vpn.networkMemory.order(pattern);
    if (ordered != pattern) {
      _vpn.log.addLog('[INFO] Trying first what worked on this network');
    }
    return ordered;
  }

  Future<void> onConnectFailed() async {
    final settings = _vpn.settings;
    final currentGroup = _vpn.groupName;
    _vpn.logAttemptFailed('core_failed', withoutAttempt: true);
    _vpn.read(lastConnectFailureProvider.notifier).state = DateTime.now();

    _vpn.connection.setError();
    await _vpn.bridge.disconnectVpn();
    _vpn.alertService.error();

    // Report VPN connection failure to Crashlytics
    _vpn.crashReportingService.recordVpnError(
      Exception('VPN connection failed'),
      StackTrace.current,
      vpnState: 'failed',
      server: currentGroup,
      protocol: 'dnstt',
      connectionMethod: settings.getPattern(),
    );
  }

  Future<void> onConnected() async {
    final vpnData = await _vpn.vpnData();
    final status = _vpn.status;
    if (status != ConnectionStatus.loading &&
        status != ConnectionStatus.analyzing) {
      return;
    }

    if (!_vpn.isReconnectMode) {
      final isTunnelReady = await _tunnels.createTunnel();
      if (!isTunnelReady) {
        await _tunnels.onTunnelFailed(_tunnels.desktop.lastError);
        return;
      }
      _vpn.isReconnectMode = true;
    }
    _vpn.connection.setConnected();
    vpnData.enableVPN();
    unawaited(_vpn.networkMemory.record(_vpn.groupName, ok: true));
    // Logged before the ping, which can be slow or fail, so a connection
    // that came up always counts.
    _vpn.logConnected();
    unawaited(_afterConnected());
  }

  Future<void> _afterConnected() async {
    await _vpn.refreshPing();
    _vpn.alertService.success();
    unawaited(
      PrivateDnsNotice(_vpn.bridge, _vpn.read(vpnUiPortProvider)).show(),
    );

    await _vpn.read(flowlineServiceProvider).saveFlowline(offlineMode: false);
  }

  /// Asks the core for its next config while connected; false when it
  /// refused or nothing is connected.
  Future<bool> nextConfig() async {
    if (_vpn.status != ConnectionStatus.connected) return false;

    final hadTunnel = _vpn.isReconnectMode;
    _vpn.isReconnectMode = false;
    // Started before the call: the core can report the new config's outcome
    // before nextStep returns.
    _vpn.logAttemptFailed('superseded');
    _vpn.attempt.start(ConnectAttempt.nextConfig);
    final switching = await _vpn.bridge.nextStep();
    if (switching) {
      _vpn.log.addLog('[INFO] Switching to the next config');
    } else {
      _vpn.attempt.end();
      _vpn.isReconnectMode = hadTunnel;
      _vpn.log.addLog('[INFO] Next config refused: no config is connected');
    }
    return switching;
  }

  Future<void> onLoading() async {
    final vpnData = await _vpn.vpnData();

    _vpn.logger.setLoading();
    _vpn.connection.setAnalyzing();
    await vpnData.disableVPN();
  }
}
