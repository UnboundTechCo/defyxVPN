import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Which optional settings rows the app shows.
class SettingsConfig {
  final bool showDestination;
  final bool showSplitTunnel;
  final bool showDeepScan;
  final bool showHealthCheck;
  final bool showKillSwitch;
  final List<SettingsItem> customItems;

  const SettingsConfig({
    this.showDestination = false,
    this.showSplitTunnel = true,
    this.showDeepScan = true,
    this.showHealthCheck = true,
    this.showKillSwitch = true,
    this.customItems = const [],
  });

  static const defaultConfig = SettingsConfig();
}
