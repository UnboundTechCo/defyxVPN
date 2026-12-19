import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';

/// Builds the fixed settings rows: destination, split tunnel, deep scan,
/// health check, kill switch and custom rows.
abstract final class SettingsItemFactory {
  /// Creates the destination navigation item
  static SettingsItem createDestinationItem({required String title}) {
    return SettingsItem(
      id: SettingsItemId.destination,
      title: title,
      isEnabled: false,
      isAccessible: true,
      sortOrder: 9999,
      itemType: SettingsItemType.navigation,
      navigationRoute: SettingsRoute.destination,
      showLeftIcon: true,
    );
  }

  /// Creates the split tunnel navigation item
  static SettingsItem createSplitTunnelItem({
    required String title,
    required String subtitle,
    bool isEnabled = false,
  }) {
    return SettingsItem(
      id: SettingsItemId.splitTunnel,
      title: title,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: 0,
      itemType: SettingsItemType.navigation,
      navigationRoute: SettingsRoute.splitTunnel,
      subtitle: subtitle,
    );
  }

  static SettingsItem createDeepScanItem({
    required String title,
    bool isEnabled = false,
  }) {
    return SettingsItem(
      id: SettingsItemId.deepScan,
      title: title,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: 0,
      itemType: SettingsItemType.toggle,
    );
  }

  static SettingsItem createHealthCheckItem({
    required String title,
    bool isEnabled = false,
  }) {
    return SettingsItem(
      id: SettingsItemId.healthCheck,
      title: title,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: 0,
      itemType: SettingsItemType.toggle,
    );
  }

  /// Creates the kill switch toggle item
  static SettingsItem createKillSwitchItem({
    required String title,
    bool isEnabled = false,
  }) {
    return SettingsItem(
      id: SettingsItemId.killSwitch,
      title: title,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: 1,
      itemType: SettingsItemType.toggle,
    );
  }

  static SettingsItem createCustomItem({
    required String id,
    required String title,
    bool isEnabled = false,
    int sortOrder = 0,
    String? description,
    String? subtitle,
    SettingsItemType itemType = SettingsItemType.toggle,
    String? navigationRoute,
    bool showLeftIcon = false,
  }) {
    return SettingsItem(
      id: id,
      title: title,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: sortOrder,
      description: description,
      subtitle: subtitle,
      itemType: itemType,
      navigationRoute: navigationRoute,
      showLeftIcon: showLeftIcon,
    );
  }

  /// Gets the enabled state from saved items
  static bool getSavedItemState(List<SettingsItem>? savedItems, String itemId) {
    return savedItems?.where((i) => i.id == itemId).firstOrNull?.isEnabled ??
        false;
  }
}
