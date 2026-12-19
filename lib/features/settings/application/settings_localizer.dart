import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// [groups] with their titles and the titles of known items in [text]'s
/// language. Other groups and items are left as they are.
Map<String, SettingsGroup> localizedSettingsGroups(
  Map<String, SettingsGroup> groups,
  SettingsText text,
) {
  final updatedGroups = Map<String, SettingsGroup>.from(groups);

  final connectionGroup = updatedGroups[SettingsGroupId.connectionMethod];
  if (connectionGroup != null) {
    final updatedItems = connectionGroup.items.map((item) {
      if (item.id == SettingsItemId.destination) {
        return item.copyWith(title: text.destinationTitle);
      }
      return item;
    }).toList();

    updatedGroups[SettingsGroupId.connectionMethod] = connectionGroup.copyWith(
      title: text.connectionMethodTitle,
      items: updatedItems,
    );
  }

  final trafficGroup = updatedGroups[SettingsGroupId.trafficControl];
  if (trafficGroup != null) {
    final updatedItems = trafficGroup.items.map((item) {
      switch (item.id) {
        case SettingsItemId.splitTunnel:
          return item.copyWith(
            title: text.splitTunnelTitle,
            subtitle: text.splitTunnelSubtitle,
          );
        case SettingsItemId.deepScan:
          return item.copyWith(title: text.deepScanTitle);
        case SettingsItemId.healthCheck:
          return item.copyWith(title: text.healthCheckTitle);
        case SettingsItemId.killSwitch:
          return item.copyWith(title: text.killSwitchTitle);
        default:
          return item;
      }
    }).toList();

    updatedGroups[SettingsGroupId.trafficControl] = trafficGroup.copyWith(
      title: text.escapeModeTitle,
      items: updatedItems,
    );
  }

  return updatedGroups;
}
