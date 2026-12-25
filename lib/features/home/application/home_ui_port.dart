import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the main screen shows from other features: the ad box, the
/// configuration feedback question, the update dialog, team notifications
/// and the app logs. app/ provides it (AppHomeUi), so home doesn't
/// import their screens.
abstract interface class HomeUiPort {
  /// The ad box. Built once per screen and kept in one place in the tree.
  Widget adBox({required Color backgroundColor, required double cornerRadius});

  /// Asks, after a connect, whether the configuration works well, once no
  /// ad shows ([adShowing]). Draws nothing itself; it lives in the tree only
  /// while the main screen does.
  Widget configFeedbackHost({required bool adShowing});

  /// Shows the update dialog [checkForUpdate] asks for: always when the
  /// update is required, else as often as its reminder rules allow.
  /// [beforeInstall] runs before an installer replaces the app on desktop.
  Future<void> checkForUpdates(
    BuildContext context,
    Future<UpdateCheck> Function() checkForUpdate, {
    Future<void> Function()? beforeInstall,
  });

  /// Shows [notification] until the user closes it.
  Future<void> showNotification(
    BuildContext context,
    AppNotification notification,
  );

  /// Opens the app logs over the screen.
  void showAppLogs(BuildContext context);
}

/// Overridden in main.dart with the app's implementation.
final homeUiPortProvider = Provider<HomeUiPort>(
  (ref) => throw UnimplementedError(
    'homeUiPortProvider must be overridden by the app',
  ),
);
