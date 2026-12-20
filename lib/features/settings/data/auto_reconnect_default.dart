import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// Auto Reconnect used to be off by default, and every install saved it so.
/// Since core 6.6.9 the connection is only watched while it is on, so it is
/// now on by default: [groups] get it turned on once. Turning it off later
/// is kept.
Future<Map<String, SettingsGroup>?> withAutoReconnectTurnedOnOnce(
  ISecureStorage? storage,
  Map<String, SettingsGroup>? groups,
) async {
  if (storage == null) return groups;
  if (await storage.read(SettingsStorageKey.autoReconnectDefault) != null) {
    return groups;
  }
  try {
    await storage.write(SettingsStorageKey.autoReconnectDefault, 'on');
  } catch (_) {
    // A failing keystore saves no settings either; turning it on again at
    // the next start changes nothing.
  }
  final traffic = groups?[SettingsGroupId.trafficControl];
  if (groups == null || traffic == null) return groups;
  return {
    ...groups,
    SettingsGroupId.trafficControl: traffic.copyWith(
      items: [
        for (final item in traffic.items)
          item.id == SettingsItemId.healthCheck
              ? item.copyWith(isEnabled: true)
              : item,
      ],
    ),
  };
}
