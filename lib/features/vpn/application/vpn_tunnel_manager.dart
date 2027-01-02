import 'dart:io';

import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_app.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_log.dart';
import 'package:defyx_vpn/features/vpn/application/apple_tunnel_watch.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/desktop_tunnel_coordinator.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:flutter/foundation.dart';

/// The system tunnel on each platform: the permission it needs, creating it
/// once the core is connected, and closing it.
class VpnTunnelManager {
  VpnTunnelManager(this._vpn) {
    desktop = DesktopTunnelCoordinator(_vpn, onTunnelFailed: onTunnelFailed);
    appleWatch = AppleTunnelWatch(_vpn, onTunnelFailed: onTunnelFailed);
  }

  final VpnContext _vpn;
  late final DesktopTunnelCoordinator desktop;
  late final AppleTunnelWatch appleWatch;

  /// Pins the platform in tests, which otherwise follow the host: the Linux
  /// CI runner would take the desktop path.
  @visibleForTesting
  static String? platformOverride;

  static String get _os => platformOverride ?? Platform.operatingSystem;

  Future<bool?> grantVpnPermission() async {
    switch (_os) {
      case 'android':
        return await _vpn.bridge.grantVpnPermission();
      case "ios":
      case "macos":
        // This starts a new tunnel process, so no tunnel is up in it yet.
        // The system can end the one before without a word from the core.
        _vpn.isReconnectMode = false;
        appleWatch.start();
        return await _vpn.bridge.connectVpn();
      case "windows":
      case "linux":
        return await desktop.prepare();
      default:
        return false;
    }
  }

  Future<bool> createTunnel() async {
    final splitTunnel = await _loggedSplitTunnel();

    switch (_os) {
      case 'android':
        return await _vpn.bridge.connectVpn(
              mode: splitTunnel.mode.coreValue,
              rules: splitTunnel.rulesPayload,
              apps: splitTunnel.appsPayload,
            ) ??
            false;
      case "ios":
      case "macos":
        return await _vpn.bridge.startTunnel(
          mode: splitTunnel.mode.coreValue,
          rules: splitTunnel.rulesPayloadWith(
            popularAppRules(splitTunnel.apps),
          ),
          apps: splitTunnel.appsPayload,
        );
      case "windows":
      case "linux":
        return await desktop.start(splitTunnel);
      default:
        return true;
    }
  }

  /// The split tunnel config the tunnel takes, told to the app's log.
  Future<SplitTunnelConfig> _loggedSplitTunnel() async {
    final notifier = _vpn.read(splitTunnelProvider.notifier);
    final saved = await notifier.loadedConfig();
    final sent = await notifier.tunnelConfig();
    splitTunnelLogLines(saved, sent).forEach(_vpn.log.addLog);
    return sent;
  }

  /// Why the last [createTunnel] failed, where the platform tells.
  Future<String?> lastError() async {
    switch (_os) {
      case "ios":
      case "macos":
        return await _vpn.bridge.getLastTunnelError();
      case "windows":
      case "linux":
        return desktop.lastError;
      default:
        return null;
    }
  }

  /// Stops a connect or a move under way. A move leaves the tunnel of the
  /// connection before it up; Android closes it only when asked to, and
  /// would send the device's traffic nowhere until the next connect.
  Future<void> cancel() async {
    await desktop.stop();
    if (_os == 'android' && await _vpn.bridge.isTunnelRunning()) {
      await _vpn.bridge.disconnectVpn();
    } else {
      await _vpn.bridge.stopVPN();
    }
  }

  Future<void> onTunnelFailed(String? reason) async {
    _vpn.log.addLog(
      '[ERROR] Tunnel not created: ${reason ?? "unknown reason"}',
    );
    _vpn.logAttemptFailed('tunnel_failed');
    await _vpn.bridge.stopVPN();
    _vpn.setConnectionTotalSteps(0);
    _vpn.setConnectionStep(0);
    _vpn.connection.setError();
    _vpn.alertService.error();

    _vpn.crashReportingService.recordVpnError(
      Exception('Tunnel not created: ${reason ?? "unknown reason"}'),
      StackTrace.current,
      vpnState: 'tunnel_failed',
    );
  }

  Future<void> onProxyStopped({required bool keepConnectionStatus}) async {
    _vpn.logAttemptFailed('stopped');
    final connectionNotifier = _vpn.connection;
    final proxyLost = _vpn.status == ConnectionStatus.connected;

    if (proxyLost && _isKillSwitchEnabled()) {
      _vpn.log.addLog('[INFO] Proxy stopped, kill switch keeps the tunnel up');
      connectionNotifier.setError();
      _vpn.alertService.error();
      return;
    }

    await closeTunnel(
      keepConnectionStatus: keepConnectionStatus,
      proxyLost: proxyLost,
    );
  }

  bool _isKillSwitchEnabled() => _vpn.settings.isKillSwitchEnabled();

  Future<void> closeTunnel({
    bool keepConnectionStatus = false,
    bool proxyLost = false,
  }) async {
    final connectionNotifier = _vpn.connection;
    final vpnData = await _vpn.vpnData();

    if (!keepConnectionStatus) {
      connectionNotifier.setDisconnecting();
    }
    await desktop.stop();
    if (_os == 'ios' || _os == 'macos' || (_os == 'android' && proxyLost)) {
      await _vpn.bridge.disconnectVpn();
    }
    await vpnData.disableVPN();
    if (!keepConnectionStatus) {
      connectionNotifier.setDisconnected();
    }
    _vpn.analyticsService.logVpnDisconnected();
    _vpn.isReconnectMode = false;
  }

  Future<void> onTunnelClosed() async {
    _vpn.logAttemptFailed('service_destroyed');
    final connectionNotifier = _vpn.connection;
    connectionNotifier.setDisconnecting();
    final vpnData = await _vpn.vpnData();
    await _vpn.bridge.stopVPN();
    await vpnData.disableVPN();
    connectionNotifier.setDisconnected();
  }
}
