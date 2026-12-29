import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';

final _countryCode = RegExp(r'^[a-z]{2}$');

/// What split tunneling does on this connection, for the app's log. [saved]
/// is the user's config; [sent] is what the tunnel takes, with the picked
/// country's sites.
///
/// Apps, websites and addresses are only counted: users share this log, and
/// what they picked says a lot about them.
List<String> splitTunnelLogLines(
  SplitTunnelConfig saved,
  SplitTunnelConfig sent,
) => [
  '[INFO] Split tunnel: ${_what(saved)}',
  if (saved.excludesGeoSite) _geoSite(saved, sent),
];

/// The user's split tunneling in one line, for a support ticket: counts and
/// countries only, like the log.
String splitTunnelInWords(SplitTunnelConfig config) => config.excludesGeoSite
    ? '${_what(config)}, and sites of ${config.geoSite!.toUpperCase()}'
    : _what(config);

String _what(SplitTunnelConfig config) => switch (config.mode) {
  SplitTunnelMode.off => 'off',
  SplitTunnelMode.excludeSelected => 'skipping the VPN: ${_picked(config)}',
  SplitTunnelMode.onlySelected => 'using the VPN, only: ${_picked(config)}',
};

String _picked(SplitTunnelConfig config) {
  List<String> values(SplitTunnelRuleType type) => [
    for (final rule in config.rules)
      if (rule.type == type) rule.value,
  ];
  final byAddress = values(SplitTunnelRuleType.geoip);
  final countries = byAddress.where(_countryCode.hasMatch).toList();
  final parts = [
    ?_count(config.apps.length, 'app', 'apps'),
    ?_count(values(SplitTunnelRuleType.domain).length, 'website', 'websites'),
    ?_count(byAddress.length - countries.length, 'address', 'addresses'),
    if (countries.isNotEmpty)
      'countries ${countries.join(' ').toUpperCase()} by address',
  ];
  return parts.isEmpty ? 'nothing picked' : parts.join(', ');
}

String _geoSite(SplitTunnelConfig saved, SplitTunnelConfig sent) {
  final country = saved.geoSite!.toUpperCase();
  final sites = sent.rules.length - saved.rules.length;
  return sites > 0
      ? '[INFO] Split tunnel: skipping the VPN: $sites sites of $country'
      : '[WARNING] Split tunnel: no sites of $country skip the VPN, '
            'its list may not be downloaded yet';
}

String? _count(int count, String one, String many) => switch (count) {
  0 => null,
  1 => '1 $one',
  _ => '$count $many',
};
