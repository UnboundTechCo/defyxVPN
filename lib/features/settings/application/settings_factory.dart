import 'package:defyx_vpn/features/settings/application/flowline_item_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_config.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_item_factory.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

export 'package:defyx_vpn/features/settings/application/settings_config.dart';

/// Entry point for building settings rows and groups with the app's
/// [SettingsConfig]. The work is done by [FlowlineItemFactory],
/// [SettingsItemFactory] and [SettingsGroupFactory].
class SettingsFactory {
  static SettingsConfig _config = SettingsConfig.defaultConfig;

  static void configure(SettingsConfig config) {
    _config = config;
  }

  static SettingsConfig get config => _config;

  static SettingsGroupFactory get _groups => SettingsGroupFactory(_config);

  /// Creates a toggle item from one flowline method; see
  /// [FlowlineItemFactory.fromFlow].
  static SettingsItem itemFromFlow(
    Map<String, dynamic> flow, {
    required int sortOrder,
    String? id,
    bool? isEnabled,
  }) => FlowlineItemFactory.fromFlow(
    flow,
    sortOrder: sortOrder,
    id: id,
    isEnabled: isEnabled,
  );

  /// Converts flowline data to settings items.
  static List<SettingsItem> flowlineToItems(List<dynamic> flowline) =>
      FlowlineItemFactory.fromFlowline(flowline);

  static SettingsItem createDestinationItem({required String title}) =>
      SettingsItemFactory.createDestinationItem(title: title);

  /// Gets the enabled state from saved items.
  static bool getSavedItemState(
    List<SettingsItem>? savedItems,
    String itemId,
  ) => SettingsItemFactory.getSavedItemState(savedItems, itemId);

  static SettingsGroup createConnectionMethodGroup({
    required String title,
    required List<SettingsItem> connectionItems,
    String? destinationTitle,
  }) => _groups.createConnectionMethodGroup(
    title: title,
    connectionItems: connectionItems,
    destinationTitle: destinationTitle,
  );

  static SettingsGroup createTrafficControlGroup({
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
  }) => _groups.createTrafficControlGroup(
    title: title,
    splitTunnelTitle: splitTunnelTitle,
    splitTunnelSubtitle: splitTunnelSubtitle,
    deepScanTitle: deepScanTitle,
    healthCheckTitle: healthCheckTitle,
    killSwitchTitle: killSwitchTitle,
    splitTunnelEnabled: splitTunnelEnabled,
    killSwitchEnabled: killSwitchEnabled,
    deepScanEnabled: deepScanEnabled,
    healthCheckEnabled: healthCheckEnabled,
  );
}
