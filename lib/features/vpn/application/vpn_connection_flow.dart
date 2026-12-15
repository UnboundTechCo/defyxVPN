import 'dart:async';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/private_dns_notice.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:flutter/widgets.dart';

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      connectionNotifier.setLoading();
      loggerNotifier.setLoading();
    });

    _vpn.alertService.heartbeat();

    final networkIsConnected = await _vpn.networkStatus.checkConnectivity();
    if (!networkIsConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        connectionNotifier.setNoInternet();
        _vpn.alertService.error();
      });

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
    final pattern = _vpn.settings.getPattern();

    final isDeep = _vpn.settings.isDeepScanEnabled();
    final healthCheckEnabled = _vpn.settings.isHealthCheckEnabled();
    _vpn.connectionStartTime = DateTime.now();
    _vpn.analyticsService.logVpnConnectAttempt(
      pattern.isEmpty ? 'auto' : pattern,
    );

    try {
      await _vpn.bridge.startVPN(
        flowLineStorage,
        pattern,
        isDeep,
        healthCheckEnabled,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _vpn.connection.setAnalyzing();
      });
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
    }
  }

  Future<void> onConnectFailed() async {
    final settings = _vpn.settings;
    final currentGroup = _vpn.groupName;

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

    // Log failure analytics
    _vpn.analyticsService.logVpnConnectionFailed(
      settings.getPattern(),
      currentGroup ?? 'unknown',
      _vpn.secondsSinceStart(),
    );
  }

  Future<void> onConnected() async {
    final status = _vpn.status;
    final vpnData = await _vpn.vpnData();
    if (status != ConnectionStatus.analyzing) {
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
    await _vpn.refreshPing();
    _vpn.alertService.success();
    unawaited(
      PrivateDnsNotice(_vpn.bridge, _vpn.read(vpnUiPortProvider)).show(),
    );

    final pattern = _vpn.settings.getPattern();
    final connectionDuration = _vpn.secondsSinceStart();
    _vpn.connectionStartTime = null;

    _vpn.analyticsService.logVpnConnected(
      pattern,
      _vpn.groupName,
      connectionDuration,
    );

    await _vpn.read(flowlineServiceProvider).saveFlowline(offlineMode: false);
  }

  Future<void> onLoading() async {
    final vpnData = await _vpn.vpnData();

    _vpn.logger.setLoading();
    _vpn.connection.setAnalyzing();
    await vpnData.disableVPN();
  }
}
