import 'dart:async';

import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/settings/application/quality_checks_setting.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/vpn/application/config_position_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connect_attempt.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/copy_block.dart';
import 'package:defyx_vpn/features/vpn/application/copy_warning.dart';
import 'package:defyx_vpn/features/vpn/application/last_failure_provider.dart';
import 'package:defyx_vpn/features/vpn/application/private_dns_notice.dart';
import 'package:defyx_vpn/features/vpn/application/report_consent.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/data/device_state.dart';
import 'package:defyx_vpn/features/vpn/domain/config_position.dart';

/// Connecting: checks, permission and the core start, then the core's
/// "connecting", "connected" and "failed" reports.
class VpnConnectionFlow {
  VpnConnectionFlow(this._vpn, this._tunnels);

  final VpnContext _vpn;
  final VpnTunnelManager _tunnels;
  late final _copyBlock = CopyBlock(
    _vpn.read(secureStorageProvider),
    _vpn.read(vpnUiPortProvider),
  );

  Future<void> connect() async {
    if (!AppIntegrity.isOfficial && await _copyBlock.stopsConnect()) return;

    final connectionNotifier = _vpn.connection;
    final loggerNotifier = _vpn.logger;

    _vpn.setConnectionStep(1);
    _vpn.read(configPositionProvider.notifier).state = const ConfigPosition();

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
        connectionMethod: _vpn.reportedMethods(),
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
    final methods =
        await _vpn.read(secureStorageProvider).read('flowLine') ?? "";
    final flowLineStorage = withReportConsent(
      methods,
      granted: TelemetryConsent.isGranted,
      link: await DeviceState.link(),
      powerSaving: await DeviceState.powerSaving(),
      qualityChecks: await _vpn
          .read(qualityChecksSettingProvider.notifier)
          .chosen(),
    );
    // Sorted when the last connection ended, unless the app wasn't running.
    _vpn.settings.sortLists();
    final pattern = _vpn.settings.getPattern();

    final isDeep = _vpn.settings.isDeepScanEnabled();
    // An attempt still open here was never ended; end it before starting
    // the next, so each attempt keeps exactly one outcome.
    _vpn.logAttemptFailed('superseded');
    _vpn.attempt.start(ConnectAttempt.attempt);
    _vpn.analyticsService.logVpnConnectAttempt(_vpn.reportedMethods());

    try {
      await _vpn.bridge.startVPN(flowLineStorage, pattern, isDeep);
      final status = _vpn.status;
      if (status != ConnectionStatus.connected &&
          status != ConnectionStatus.error) {
        _vpn.connection.setAnalyzing();
        await _tunnels.appleWatch.check();
      }
    } catch (e, stack) {
      // Report VPN start error
      _vpn.crashReportingService.recordVpnError(
        e,
        stack,
        vpnState: 'starting',
        connectionMethod: _vpn.reportedMethods(),
      );

      _vpn.connection.setError();
      _vpn.alertService.error();
      _vpn.log.addLog('[ERROR] Failed to start VPN: $e');
      _vpn.logAttemptFailed('start_error');
    }
  }

  Future<void> onConnectFailed() async {
    final method = _vpn.reportedMethod();
    _vpn.logAttemptFailed('core_failed', withoutAttempt: true);
    _vpn.read(lastConnectFailureProvider.notifier).state = DateTime.now();

    _vpn.connection.setError(everyMethodFailed: true);
    await _vpn.bridge.disconnectVpn();
    _vpn.alertService.error();

    // Report VPN connection failure to Crashlytics
    _vpn.crashReportingService.recordVpnError(
      Exception('VPN connection failed'),
      StackTrace.current,
      vpnState: 'failed',
      server: method,
      protocol: 'dnstt',
      connectionMethod: _vpn.reportedMethods(),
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
        await _tunnels.onTunnelFailed(await _tunnels.lastError());
        return;
      }
      _vpn.isReconnectMode = true;
    }
    _vpn.connection.setConnected();
    vpnData.enableVPN();
    // Logged before the ping, which can be slow or fail, so a connection
    // that came up always counts.
    _vpn.logConnected();
    unawaited(_afterConnected());
  }

  Future<void> _afterConnected() async {
    await _vpn.refreshPing();
    _vpn.alertService.success();
    unawaited(_showNotices());

    await _vpn
        .read(flowlineServiceProvider)
        .saveFlowline(
          offlineMode: false,
          forceUpdate: _vpn.read(sessionTokensProvider).resume(),
        );
    unawaited(_vpn.read(splitTunnelProvider.notifier).refreshGeoSites());
  }

  /// One after the other: each waits until the one before is closed.
  Future<void> _showNotices() async {
    final ui = _vpn.read(vpnUiPortProvider);
    await PrivateDnsNotice(_vpn.bridge, ui).show();
    await CopyWarning(_vpn.read(secureStorageProvider), ui).show();
  }

  Future<void> onLoading() async {
    final vpnData = await _vpn.vpnData();

    _vpn.logger.setLoading();
    _vpn.connection.setAnalyzing();
    await vpnData.disableVPN();
  }
}
