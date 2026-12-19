import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What Settings opens from other features. app/ provides it
/// (AppSettingsUi).
abstract interface class SettingsUiPort {
  /// Opens the app logs over the screen.
  void showAppLogs(BuildContext context);
}

/// Overridden in main.dart with the app's implementation.
final settingsUiPortProvider = Provider<SettingsUiPort>(
  (ref) => throw UnimplementedError(
    'settingsUiPortProvider must be overridden by the app',
  ),
);
