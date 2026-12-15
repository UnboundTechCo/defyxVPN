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
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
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
  }) : log = log ?? Log(),
       analyticsService = analyticsService ?? FirebaseAnalyticsService(),
       crashReportingService = crashReportingService ?? CrashReportingService(),
       alertService = alertService ?? AlertService(),
       bridge = bridge ?? VpnBridge(),
       networkStatus = networkStatus ?? NetworkStatus();

  final Log log;
  final FirebaseAnalyticsService analyticsService;
  final CrashReportingService crashReportingService;
  final AlertService alertService;
  final VpnBridge bridge;
  final NetworkStatus networkStatus;

  /// Set once when the VPN starts.
  late final ProviderContainer container;

  /// Set once a tunnel is up, so the next "connected" reuses it.
  bool isReconnectMode = false;

  /// When the current connection attempt started, for its duration.
  DateTime? connectionStartTime;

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

  /// Seconds since [connectionStartTime], or 0 when it is unset.
  int secondsSinceStart([DateTime? now]) => connectionStartTime == null
      ? 0
      : (now ?? DateTime.now()).difference(connectionStartTime!).inSeconds;
}
