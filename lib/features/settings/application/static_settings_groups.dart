import 'package:defyx_vpn/features/settings/application/settings_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// Whether the switch [itemId] in the [saved] traffic control group is on.
bool trafficSwitchOn(SettingsGroup? saved, String itemId) =>
    SettingsFactory.getSavedItemState(saved?.items, itemId);

/// Whether Auto Reconnect is on in [saved]: on unless the user turned it
/// off, so also when nothing is saved yet.
bool autoReconnectOn(SettingsGroup? saved) =>
    saved?.items
        .where((item) => item.id == SettingsItemId.healthCheck)
        .firstOrNull
        ?.isEnabled ??
    true;

/// The traffic control (escape mode) group, keeping the switches of [saved].
SettingsGroup trafficControlGroup(SettingsGroup? saved, SettingsText text) {
  return SettingsFactory.createTrafficControlGroup(
    title: text.escapeModeTitle,
    splitTunnelTitle: text.splitTunnelTitle,
    splitTunnelSubtitle: text.splitTunnelSubtitle,
    deepScanTitle: text.deepScanTitle,
    healthCheckTitle: text.healthCheckTitle,
    killSwitchTitle: text.killSwitchTitle,
    splitTunnelEnabled: trafficSwitchOn(saved, SettingsItemId.splitTunnel),
    killSwitchEnabled: trafficSwitchOn(saved, SettingsItemId.killSwitch),
    deepScanEnabled: trafficSwitchOn(saved, SettingsItemId.deepScan),
    healthCheckEnabled: autoReconnectOn(saved),
  );
}

/// [groups] with the traffic control group rebuilt (keeping its switches)
/// and the retired privacy group dropped.
Map<String, SettingsGroup> withStaticGroups(
  Map<String, SettingsGroup> groups,
  SettingsText text,
) {
  final updatedGroups = Map<String, SettingsGroup>.from(groups);
  updatedGroups[SettingsGroupId.trafficControl] = trafficControlGroup(
    groups[SettingsGroupId.trafficControl],
    text,
  );
  // Share Diagnostics moved to the Diagnostics & Experiments dialog; drop
  // the privacy group that dev builds saved for it.
  updatedGroups.remove('privacy');
  return updatedGroups;
}
