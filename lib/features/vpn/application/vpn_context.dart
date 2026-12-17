import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/platform/alert_service.dart';
import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/logs/application/logs_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:defyx_vpn/features/vpn/application/connect_attempt.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/network_memory_store.dart';
import 'package:defyx_vpn/features/vpn/data/network_status.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_data.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_data_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the VPN's parts share: the app's provider container, the services
/// they report to, and the state of the current connection. The services
/// default to the app's singletons; tests pass fakes.
class VpnContext {
  VpnContext({
    Log? log,
    FirebaseAnalyticsService? analyticsService,
    CrashReportingService? crashReportingService,
    AlertService? alertService,
    VpnBridge? bridge,
    NetworkStatus? networkStatus,
    NetworkMemoryStore? networkMemory,
  }) : log = log ?? Log(),
       analyticsService = analyticsService ?? FirebaseAnalyticsService(),
       crashReportingService = crashReportingService ?? CrashReportingService(),
       alertService = alertService ?? AlertService(),
       bridge = bridge ?? VpnBridge(),
       networkStatus = networkStatus ?? NetworkStatus(),
       networkMemory = networkMemory ?? NetworkMemoryStore.instance;

  final Log log;

  /// Replaced in tests, through `VPN.analyticsService`.
  FirebaseAnalyticsService analyticsService;
  final CrashReportingService crashReportingService;
  final AlertService alertService;
  final VpnBridge bridge;
  final NetworkStatus networkStatus;

  /// Which method worked on which network, on this device (R4).
  final NetworkMemoryStore networkMemory;

  /// Set once when the VPN starts.
  late final ProviderContainer container;

  /// Set once a tunnel is up, so the next "connected" reuses it.
  bool isReconnectMode = false;

  /// The connect attempt in progress, ended with exactly one outcome.
  final attempt = ConnectAttempt();

  T read<T>(ProviderListenable<T> provider) => container.read(provider);

  ConnectionStateNotifier get connection =>
      read(connectionStateProvider.notifier);

  ConnectionStatus get status => read(connectionStateProvider).status;

  LoggerStateNotifier get logger => read(loggerStateProvider.notifier);

  SettingsNotifier get settings => read(settingsProvider.notifier);

  String? get groupName => read(groupStateProvider).groupName;

  Future<IVPNData> vpnData() => read(vpnDataProvider.future);

  void setConnectionStep(int step) =>
      read(flowLineProvider.notifier).setStep(step);

  void setConnectionTotalSteps(int totalSteps) =>
      read(flowLineProvider.notifier).setTotalSteps(totalSteps);

  /// Shows the loading ping and flag, then the fresh ping.
  Future<void> refreshPing() async {
    read(flagLoadingProvider.notifier).state = true;
    read(pingLoadingProvider.notifier).state = true;
    read(pingProvider.notifier).state = await networkStatus.getPing();
    read(pingLoadingProvider.notifier).state = false;
  }

  /// The fresh ping, shown only while connected.
  Future<void> updatePingIfConnected() async {
    if (status != ConnectionStatus.connected) {
      return;
    }

    read(pingProvider.notifier).state = await networkStatus.getPing();
  }

  /// The connection method set in settings, or `auto`.
  String connectionMethod() {
    final pattern = settings.getPattern();
    return pattern.isEmpty ? 'auto' : pattern;
  }

  /// Logs `vpn_connected` as soon as the connection is up, for the pending
  /// attempt or, with none, for a reconnect.
  void logConnected() {
    final ended = attempt.end();
    analyticsService.logVpnConnected(
      connectionMethod(),
      groupName,
      ended?.seconds ?? 0,
      trigger: ended?.trigger ?? ConnectAttempt.reconnect,
    );
  }

  /// Logs `vpn_connection_failed` with [reason] for the pending attempt, once.
  /// With none pending only a failure the core reports is logged (trigger
  /// `reconnect`): the other endings then belong to no attempt.
  void logAttemptFailed(String reason, {bool withoutAttempt = false}) {
    final ended = attempt.end();
    if (ended == null && !withoutAttempt) return;
    analyticsService.logVpnConnectionFailed(
      connectionMethod(),
      groupName ?? 'unknown',
      ended?.seconds ?? 0,
      reason: reason,
      trigger: ended?.trigger ?? ConnectAttempt.reconnect,
    );
  }
}
