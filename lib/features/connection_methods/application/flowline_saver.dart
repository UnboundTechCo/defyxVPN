import 'dart:convert';

import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';

/// Writes the parts of a decoded flowline payload to secure storage.
class FlowlineSaver {
  const FlowlineSaver(this._storage, {required this.onSettingsSaved});

  final ISecureStorage _storage;

  /// Called right after the flowline settings are written.
  final void Function() onSettingsSaved;

  /// Saves the advertise, settings, notifications, tips and version data
  /// of [decoded].
  Future<void> savePayload(Map<dynamic, dynamic> decoded) async {
    final advertiseStorageMap = {'api_advertise': decoded['advertise']};
    final appBuildType = GlobalVars.appBuildType;
    final version = forStore(decoded['version'], appBuildType);

    // Cached blobs from older app versions may not have a 'settings' field.
    final settingsStorageMap =
        (decoded['settings'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    await _storage.writeMap(apiAvertiseKey, advertiseStorageMap);
    await _storage.writeMap(flowlineSettingsKey, settingsStorageMap);
    // Before onSettingsSaved: its revision makes the app read them again.
    await _storage.write(
      apiNotificationsKey,
      json.encode(notificationsOf(decoded)),
    );
    onSettingsSaved();

    // Save tips if available
    if (decoded['tips'] != null) {
      final tipsJson = json.encode(decoded['tips']);
      await _storage.write(apiTipsKey, tipsJson);
    }

    final forceUpdateMap = decoded['forceUpdate'] as Map?;
    final versionStorageMap = {
      'api_app_version': version,
      'minForcedVersion': minimumForcedVersion(forceUpdateMap, version),
      copyWarningOffField: forceUpdateMap?['unofficial'] == false,
      copyBlockedField: forceUpdateMap?[AppIntegrity.signer] == true,
      'recommendedVersion': recommendedVersionFor(
        forStore(decoded['recommendedVersion'], appBuildType),
        version,
      ),
      'changeLog': (decoded['changeLog'] as Map?)?[version],
      // Files the app can install itself (docs/AUTO_UPDATE.md).
      'downloads': forStore(decoded['downloads'], appBuildType),
    };

    await _storage.writeMap(apiVersionParametersKey, versionStorageMap);
  }

  /// The payload's `notifications`; none when it has no such list.
  static List<dynamic> notificationsOf(Map<dynamic, dynamic> decoded) {
    final notifications = decoded['notifications'];
    return notifications is List ? notifications : const [];
  }

  /// Saves the connection methods.
  Future<void> saveMethods(Object? methods) =>
      _storage.write(flowLineKey, json.encode(methods));
}
