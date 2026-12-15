import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_connection_flow.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_event_handler.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_stop_flow.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_telemetry.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tunnel_manager.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/desktop_tunnel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's VPN: one instance, set up with the app's provider container the
/// first time it is asked for. The work is done by its parts (connection
/// flow, tunnel manager, event handler, telemetry); this keeps the API.
class VPN {
  static final VPN _instance = VPN._internal();

  factory VPN(ProviderContainer container) {
    _instance._init(container);
    return _instance;
  }

  VPN._internal();

  final _vpn = VpnContext();
  late final _tunnels = VpnTunnelManager(_vpn);
  late final _flow = VpnConnectionFlow(_vpn, _tunnels);
  late final _telemetry = VpnTelemetry(_vpn);
  late final _events = VpnEventHandler(_vpn, _flow, _tunnels, _telemetry);
  late final _stop = VpnStopFlow(_vpn, _tunnels);

  Log get log => _vpn.log;
  FirebaseAnalyticsService get analyticsService => _vpn.analyticsService;
  CrashReportingService get crashReportingService => _vpn.crashReportingService;
  AlertService get alertService => _vpn.alertService;

  String? _lastRoute;
  final _eventChannel = EventChannel("com.defyx.progress_events");
  final _crashEventChannel = EventChannel("com.defyx.crash_events");

  Stream<String> get vpnUpdates =>
      _eventChannel.receiveBroadcastStream().map((event) => event.toString());

  Stream<Map<dynamic, dynamic>> get crashUpdates =>
      _crashEventChannel.receiveBroadcastStream().cast<Map<dynamic, dynamic>>();

  bool _initialized = false;
  StreamSubscription<String>? _vpnSub;
  StreamSubscription<Map<dynamic, dynamic>>? _crashSub;

  void _init(ProviderContainer container) {
    if (_initialized) return;
    _initialized = true;
    _vpn.container = container;

    _vpn.settings.saveState();

    alertService.init();
    DesktopTunnel.instance.onLog = (message) {
      log.addLog('[TUN] $message');
      debugPrint('[TUN] $message');
    };
    _loadChangeRootListener();
    log.logAppVersion();
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final offsetInHours = offset.inMinutes / 60.0;
    // Not awaited: a failure must not become an uncaught error.
    _vpn.bridge
        .setTimezone(offsetInHours.toString())
        .catchError((Object e) => debugPrint('setTimezone failed: $e'));
    vpnUpdates.listen((msg) {
      _events.handle(msg);
    });

    // Listen for Go crash events and report to Crashlytics.
    // Android, iOS and macOS implement the crash_events channel natively;
    // Windows and Linux don't (MissingPluginException).
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      crashUpdates.listen((crashData) {
        _telemetry.handleCrashEvent(crashData);
      });
    }
  }

  void dispose() {
    _vpnSub?.cancel();
    _crashSub?.cancel();
  }

  Future<void> autoConnect() async {
    if (_vpn.status == ConnectionStatus.disconnected) {
      log.addLog('[INFO] Auto-connect triggered');
      await _flow.connect();
    } else {
      log.addLog(
        '[INFO] Auto-connect skipped - already connected or connecting',
      );
    }
  }

  void _loadChangeRootListener() {
    final ui = _vpn.read(vpnUiPortProvider);
    ui.routeChanges.addListener(() {
      final currentRoute = ui.currentRoute;
      if (currentRoute == _lastRoute) {
        return;
      }
      _lastRoute = currentRoute;
      if (currentRoute == DefyxVPNRoutes.main.route) {
        _updatePing();
      }
    });
  }

  Future<void> refreshPing() => _vpn.refreshPing();

  Future<void> handleConnectionButton(WidgetRef ref) async {
    final connectionState = ref.read(connectionStateProvider);
    switch (connectionState.status) {
      case ConnectionStatus.connected:
        await _stop.disconnect(ref);
        return;
      case ConnectionStatus.analyzing:
        await _stop.stopVPN(ref);
        return;
      case ConnectionStatus.disconnected:
      case ConnectionStatus.error:
      case ConnectionStatus.noInternet:
        await _flow.connect();
        return;
      case ConnectionStatus.loading:
      default:
        break;
    }
  }

  Future<void> disconnectIfRunning(WidgetRef ref) async {
    switch (ref.read(connectionStateProvider).status) {
      case ConnectionStatus.connected:
        await _stop.disconnect(ref);
        return;
      case ConnectionStatus.analyzing:
      case ConnectionStatus.loading:
        await _stop.stopVPN(ref);
        return;
      default:
        return;
    }
  }

  Future<void> getVPNStatus() async {
    final status = await _vpn.bridge.getVpnStatus();
    log.addLog("VPN status: $status");
    if (status == "connected") {
      _vpn.connection.setConnected();
      await refreshPing();
    } else {
      _vpn.connection.setDisconnected();
    }
  }

  Future<void> initVPN() async {
    _vpn.read(settingsLoadingProvider.notifier).state = true;
    try {
      await _vpn.read(flowlineServiceProvider).saveFlowline(offlineMode: true);
      _vpn.bridge.setAsnName();
      unawaited(
        _vpn.read(flowlineServiceProvider).saveFlowline(offlineMode: false),
      );
    } catch (e) {
      // A saveFlowline failure must not block splash navigation to the main screen.
      debugPrint('initVPN failed: $e');
    } finally {
      _vpn.read(settingsLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _updatePing() async {
    if (_vpn.status != ConnectionStatus.connected) {
      return;
    }

    _vpn.read(pingProvider.notifier).state = await _vpn.networkStatus.getPing();
  }
}
