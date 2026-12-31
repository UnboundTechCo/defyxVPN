import 'package:defyx_vpn/core/logging/log_redactor.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_log.dart';

/// The app's settings as a ticket tells them to support staff, one a line,
/// in English. [tried]: the connection methods that are on, in order;
/// [builtIn]: every built-in one.
///
/// Says nothing about the person: apps, websites and addresses of split
/// tunneling are only counted, and a method that isn't built in is named by
/// its kind and country, never by its title or seller. With [importedMethods]
/// the titles come from the user's own file, so none is named.
String ticketSettingsText({
  required String language,
  required bool killSwitch,
  required bool deepScan,
  required SplitTunnelConfig splitTunnel,
  required List<SettingsItem> tried,
  required List<SettingsItem> builtIn,
  required bool importedMethods,
}) {
  final on = {for (final item in tried) item.id};
  final off = [
    for (final item in builtIn)
      if (!on.contains(item.id)) item,
  ];
  String named(List<SettingsItem> methods) =>
      _named([for (final item in methods) _name(item, importedMethods)]);
  return redactLog(
    [
      'Kill switch: ${_onOff(killSwitch)}',
      'Deep scan: ${_onOff(deepScan)}',
      'Split tunnel: ${splitTunnelInWords(splitTunnel)}',
      if (tried.isNotEmpty) 'Methods on, in order: ${named(tried)}',
      if (off.isNotEmpty) 'Built-in methods off: ${named(off)}',
      if (importedMethods) 'Methods come from an imported file',
      'Language: $language',
    ].join('\n'),
  );
}

String _onOff(bool on) => on ? 'on' : 'off';

/// [methods] in order, neighbours with the same name once: "Premium DE ×3".
String _named(List<String> methods) {
  final names = <(String, int)>[];
  for (final name in methods) {
    if (names.isNotEmpty && names.last.$1 == name) {
      names.last = (name, names.last.$2 + 1);
    } else {
      names.add((name, 1));
    }
  }
  return [
    for (final (name, count) in names) count == 1 ? name : '$name ×$count',
  ].join(', ');
}

String _name(SettingsItem method, bool imported) {
  final kind = switch (method.section) {
    MethodSection.builtIn => imported ? 'Imported' : method.title,
    MethodSection.premium => 'Premium',
    MethodSection.market => 'Market',
    MethodSection.rewards => 'Reward',
  };
  final country = method.section == MethodSection.builtIn
      ? null
      : method.country?.toUpperCase();
  return country == null || country.isEmpty ? kind : '$kind $country';
}
