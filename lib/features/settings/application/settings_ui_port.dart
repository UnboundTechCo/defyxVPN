import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What Settings opens from other features, and what other features open
/// of Settings. app/ provides it (AppFeatureUi).
abstract interface class SettingsUiPort {
  /// Opens the app logs over the screen.
  void showAppLogs(BuildContext context);

  /// Opens the crashes of earlier runs kept on the device.
  void showCrashLogs(BuildContext context);

  /// Opens Diagnostics & Experiments, where the Defyx Assistant's sharing
  /// switches are.
  void showDiagnostics(BuildContext context);
}

/// Overridden in main.dart with the app's implementation.
final settingsUiPortProvider = Provider<SettingsUiPort>(
  (ref) => throw UnimplementedError(
    'settingsUiPortProvider must be overridden by the app',
  ),
);
