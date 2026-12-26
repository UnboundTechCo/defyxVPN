import 'package:defyx_vpn/features/ads/presentation/ads_widget.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:defyx_vpn/features/home/application/home_ui_port.dart';
import 'package:defyx_vpn/features/logs/presentation/crash_logs_dialog.dart';
import 'package:defyx_vpn/features/logs/presentation/log_screen.dart';
import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:defyx_vpn/features/notifications/presentation/notification_dialog.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/features/vpn/presentation/config_feedback_host.dart';
import 'package:flutter/widgets.dart';

/// The pieces of other features that Home and Settings show.
class AppFeatureUi implements HomeUiPort, SettingsUiPort {
  const AppFeatureUi();

  @override
  Widget adBox({
    required Color backgroundColor,
    required double cornerRadius,
  }) => AdsWidget(backgroundColor: backgroundColor, cornerRadius: cornerRadius);

  @override
  Widget configFeedbackHost({required bool adShowing}) =>
      ConfigFeedbackHost(adShowing: adShowing);

  @override
  Future<void> checkForUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate, {
    Future<void> Function()? beforeInstall,
  }) => UpdateDialogHandler.checkAndShowUpdates(
    context,
    checkForUpdate,
    beforeInstall: beforeInstall,
  );

  @override
  Future<void> showNotification(
    BuildContext context,
    AppNotification notification,
  ) => NotificationDialog.show(context, notification);

  @override
  void showAppLogs(BuildContext context) => showAppLogsOverlay(context);

  @override
  void showCrashLogs(BuildContext context) => CrashLogsDialog.show(context);

  @override
  void showDiagnostics(BuildContext context) =>
      DiagnosticsExperimentsDialog.show(context);
}

/// For main.dart's ProviderScope.
final appFeatureUiOverrides = [
  homeUiPortProvider.overrideWithValue(const AppFeatureUi()),
  settingsUiPortProvider.overrideWithValue(const AppFeatureUi()),
];
