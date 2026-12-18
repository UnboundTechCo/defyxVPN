import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:defyx_vpn/features/settings/data/auto_reconnect_default.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// Reads and writes the settings groups and the saved flowline in secure
/// storage, under the same keys as before.
class SettingsStore {
  SettingsStore(this._storage);

  final ISecureStorage? _storage;

  /// Every saved group, or null when none are saved or they don't parse.
  Future<Map<String, SettingsGroup>?> loadGroups() async {
    final jsonString = await _storage?.read(SettingsStorageKey.appSettings);
    if (jsonString == null) return null;

    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      return decoded.map(
        (key, value) => MapEntry(key, SettingsGroup.fromJson(value)),
      );
    } catch (e) {
      AppLog.error('Failed to load settings: $e');
      return null;
    }
  }

  /// [loadGroups], with defaults that changed since they were saved
  /// brought up to date.
  Future<Map<String, SettingsGroup>?> loadCurrentGroups() async =>
      withAutoReconnectTurnedOnOnce(_storage, await loadGroups());

  /// The saved group [groupId], or null when it isn't saved. Throws when
  /// the saved settings don't parse.
  Future<SettingsGroup?> readGroup(String groupId) async {
    final settingsJson = await _storage?.read(SettingsStorageKey.appSettings);
    if (settingsJson == null) return null;

    final Map<String, dynamic> savedData = jsonDecode(settingsJson);
    if (!savedData.containsKey(groupId)) return null;
    return SettingsGroup.fromJson(
      Map<String, dynamic>.from(savedData[groupId]),
    );
  }

  Future<void> saveGroups(Map<String, SettingsGroup> groups) async {
    final jsonMap = groups.map((key, group) => MapEntry(key, group.toJson()));
    final jsonString = jsonEncode(jsonMap);
    // Callers don't await this. On some devices the keystore fails ("Failed
    // to generate key pair"); the settings then only last until restart.
    try {
      await _storage?.write(SettingsStorageKey.appSettings, jsonString);
    } catch (e, stack) {
      AppLog.error('Failed to save settings: $e');
      CrashReportingService().recordError(
        e,
        stack,
        reason: 'Settings not saved (secure storage)',
      );
    }
  }

  /// The saved flowline, or an empty list when none is saved or it
  /// doesn't parse.
  Future<List<dynamic>> loadFlowline() async {
    final flowLineStorage = await _storage?.read(flowLineKey);
    if (flowLineStorage == null) return [];
    try {
      return json.decode(flowLineStorage) as List<dynamic>;
    } catch (_) {
      return [];
    }
  }
}
