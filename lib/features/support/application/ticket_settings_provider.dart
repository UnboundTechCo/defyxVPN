import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/static_settings_groups.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/support/domain/ticket_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads the app's settings for a ticket, as they are when it is opened.
/// Null when they can't be read: the ticket goes without them.
final ticketSettingsProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    try {
      return await _read(ref).timeout(const Duration(seconds: 3));
    } catch (error) {
      AppLog.warning('No app settings for the ticket: ${error.runtimeType}');
      return null;
    }
  },
);

Future<String> _read(Ref ref) async {
  final splitTunnel = await ref
      .read(splitTunnelProvider.notifier)
      .loadedConfig();
  final groups = ref.read(settingsProvider).groups;
  final traffic = groups[SettingsGroupId.trafficControl];
  final methods = groups[SettingsGroupId.connectionMethod];
  final language = ref.read(languageProvider);
  return ticketSettingsText(
    language:
        '${language.language.code}${language.isAutoDetect ? ' (automatic)' : ''}',
    killSwitch: trafficSwitchOn(traffic, SettingsItemId.killSwitch),
    deepScan: trafficSwitchOn(traffic, SettingsItemId.deepScan),
    splitTunnel: splitTunnel,
    tried: methods == null ? const [] : activeConnectionMethods(methods),
    builtIn: [
      for (final item in methods?.items ?? const <SettingsItem>[])
        if (item.itemType != SettingsItemType.navigation &&
            item.section == MethodSection.builtIn)
          item,
    ],
    importedMethods:
        ref.read(flowLineProvider).mode == FlowLineNotifier.importedMode,
  );
}
