import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/application/settings_config.dart';
import 'package:defyx_vpn/features/settings/application/settings_item_factory.dart';

/// Builds the connection-method and traffic-control groups, showing the
/// optional rows [config] turns on.
class SettingsGroupFactory {
  const SettingsGroupFactory(this.config);

  final SettingsConfig config;

  /// Creates the connection method group with flowline items
  SettingsGroup createConnectionMethodGroup({
    required String title,
    required List<SettingsItem> connectionItems,
    String? destinationTitle,
  }) {
    final List<SettingsItem> items = [...connectionItems];

    if (config.showDestination && destinationTitle != null) {
      items.add(
        SettingsItemFactory.createDestinationItem(title: destinationTitle),
      );
    }

    items.addAll(
      config.customItems.where((item) => item.id.startsWith('connection_')),
    );

    return SettingsGroup(
      id: SettingsGroupId.connectionMethod,
      title: title,
      isDraggable: true,
      items: items,
    );
  }

  /// Creates the traffic control group
  SettingsGroup createTrafficControlGroup({
    required String title,
    String? splitTunnelTitle,
    String? splitTunnelSubtitle,
    String? deepScanTitle,
    String? healthCheckTitle,
    String? killSwitchTitle,
    bool splitTunnelEnabled = false,
    bool killSwitchEnabled = false,
    bool deepScanEnabled = false,
    bool healthCheckEnabled = false,
  }) {
    final List<SettingsItem> items = [];

    if (config.showSplitTunnel &&
        splitTunnelTitle != null &&
        splitTunnelSubtitle != null) {
      items.add(
        SettingsItemFactory.createSplitTunnelItem(
          title: splitTunnelTitle,
          subtitle: splitTunnelSubtitle,
          isEnabled: splitTunnelEnabled,
        ),
      );
    }

    if (config.showDeepScan && deepScanTitle != null) {
      items.add(
        SettingsItemFactory.createDeepScanItem(
          title: deepScanTitle,
          isEnabled: deepScanEnabled,
        ),
      );
    }

    if (config.showHealthCheck && healthCheckTitle != null) {
      items.add(
        SettingsItemFactory.createHealthCheckItem(
          title: healthCheckTitle,
          isEnabled: healthCheckEnabled,
        ),
      );
    }

    if (config.showKillSwitch && killSwitchTitle != null) {
      items.add(
        SettingsItemFactory.createKillSwitchItem(
          title: killSwitchTitle,
          isEnabled: killSwitchEnabled,
        ),
      );
    }

    items.addAll(
      config.customItems.where((item) => item.id.startsWith('traffic_')),
    );

    return SettingsGroup(
      id: SettingsGroupId.trafficControl,
      title: title,
      isDraggable: false,
      items: items,
    );
  }
}
