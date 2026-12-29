import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_state.dart';
import 'package:defyx_vpn/features/settings/application/static_settings_groups.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_network_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the main screen says under the status after a failed connect.
enum FailedConnectNote {
  /// The network is the cause: abroad is cut, or there is no internet.
  abroadCut,
  offline,

  /// The user can change something to get through.
  turnBuiltInOn,
  turnDeepScanOn,
}

/// The note for now; null when there is nothing to say.
final failedConnectNoteProvider = Provider<FailedConnectNote?>((ref) {
  final connection = ref.watch(connectionStateProvider);
  if (connection.status != ConnectionStatus.error) return null;
  return switch (ref.watch(coreNetworkStatusProvider)) {
    CoreNetworkStatus.internationalCut => FailedConnectNote.abroadCut,
    CoreNetworkStatus.offline => FailedConnectNote.offline,
    _ when connection.everyMethodFailed => _whatHelps(
      ref.watch(settingsProvider),
    ),
    _ => null,
  };
});

FailedConnectNote? _whatHelps(SettingsState settings) {
  final methods = settings.getGroup(SettingsGroupId.connectionMethod);
  if (methods != null && builtInMethodsOff(methods)) {
    return FailedConnectNote.turnBuiltInOn;
  }
  final traffic = settings.getGroup(SettingsGroupId.trafficControl);
  if (trafficSwitchOn(traffic, SettingsItemId.deepScan)) return null;
  return FailedConnectNote.turnDeepScanOn;
}
