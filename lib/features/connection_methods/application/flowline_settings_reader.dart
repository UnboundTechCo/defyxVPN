import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';

/// The flowline settings saved in [storage]: null when none are saved or
/// they can't be read, and empty settings when they can't be parsed.
Future<FlowlineSettings?> readSavedFlowlineSettings(
  ISecureStorage storage,
) async {
  final String? settingsString;
  try {
    settingsString = await storage.read(flowlineSettingsKey);
  } catch (e) {
    AppLog.error('Failed to read flowline settings: $e');
    return null;
  }
  if (settingsString == null || settingsString.isEmpty) return null;

  try {
    final decodedSettings = json.decode(settingsString);
    return FlowlineSettings.fromJson(decodedSettings);
  } catch (e, stack) {
    AppLog.error('Failed to read flowline settings: $e');
    await DesktopErrorLogger().logError(
      'FlowlineService.getFlowlineSettings',
      e,
      stack,
    );
    return FlowlineSettings(disabledAdmob: [], baseUrls: []);
  }
}
