import 'package:defyx_vpn/features/ads/presentation/ads_widget.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/app_update/presentation/update_dialog_handler.dart';
import 'package:defyx_vpn/features/home/application/home_ui_port.dart';
import 'package:defyx_vpn/features/logs/presentation/log_screen.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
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
  Future<void> checkForUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate,
  ) => UpdateDialogHandler.checkAndShowUpdates(context, checkForUpdate);

  @override
  void showAppLogs(BuildContext context) => showAppLogsOverlay(context);
}

/// For main.dart's ProviderScope.
final appFeatureUiOverrides = [
  homeUiPortProvider.overrideWithValue(const AppFeatureUi()),
  settingsUiPortProvider.overrideWithValue(const AppFeatureUi()),
];
