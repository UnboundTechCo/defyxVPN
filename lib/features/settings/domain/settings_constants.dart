// Group IDs
abstract class SettingsGroupId {
  static const connectionMethod = 'connection_method';
  static const trafficControl = 'traffic_control';
}

// Group Titles
abstract class SettingsGroupTitle {
  static const connectionMethod = 'CONNECTION METHOD';
  static const trafficControl = 'ESCAPE MODE';
}

// Item IDs
abstract class SettingsItemId {
  static const destination = 'destination';
  static const splitTunnel = 'split_tunnel';
  static const killSwitch = 'kill_switch';
  static const deepScan = 'deep_scan';
  // Shown as Auto Reconnect; the id is kept so saved choices still load.
  static const healthCheck = 'health_check';
}

// Item Titles
abstract class SettingsItemTitle {
  static const destination = 'DESTINATION';
  static const splitTunnel = 'SPLIT TUNNEL';
  static const killSwitch = 'KILL SWITCH';
  static const deepScan = 'DEEP SCAN';
  static const healthCheck = 'AUTO RECONNECT';
}

// Navigation Routes
abstract class SettingsRoute {
  static const destination = '/settings/destination';
  static const splitTunnel = '/settings/split_tunnel';
}

// Subtitles
abstract class SettingsSubtitle {
  static const splitTunnelIncluded = 'INCLUDED';
}

// Messages
abstract class SettingsMessage {
  static const atLeastOneCoreRequired = 'At least one core must remain enabled';
}

// Storage Keys
abstract class SettingsStorageKey {
  static const appSettings = 'app_settings_v2';
  static const splitTunnel = 'split_tunnel_v1';
  // Set once Auto Reconnect was turned on for an install, see
  // withAutoReconnectTurnedOnOnce.
  static const autoReconnectDefault = 'auto_reconnect_default_v1';
}
