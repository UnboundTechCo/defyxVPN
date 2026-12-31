import 'split_tunnel_config.dart';

class SplitTunnelSelectionImport {
  final List<String> domain;
  final List<String> geoip;
  final List<String> apps;
  final SplitTunnelMode? mode;
  final bool hasDomainSection;
  final bool hasGeoipSection;
  final bool hasAppsSection;

  const SplitTunnelSelectionImport({
    this.domain = const [],
    this.geoip = const [],
    this.apps = const [],
    this.mode,
    this.hasDomainSection = false,
    this.hasGeoipSection = false,
    this.hasAppsSection = false,
  });
}

SplitTunnelConfig applySplitTunnelSelection(
  SplitTunnelConfig config,
  SplitTunnelSelectionImport selection, {
  Iterable<String>? apps,
}) {
  var rules = config.rules;
  if (selection.hasDomainSection) {
    rules = _replaceRules(rules, SplitTunnelRuleType.domain, selection.domain);
  }
  if (selection.hasGeoipSection) {
    rules = _replaceRules(rules, SplitTunnelRuleType.geoip, selection.geoip);
  }
  return config.copyWith(
    rules: rules,
    apps: apps?.toList() ?? config.apps,
    mode: selection.mode ?? config.mode,
  );
}

List<SplitTunnelRule> _replaceRules(
  Iterable<SplitTunnelRule> rules,
  SplitTunnelRuleType type,
  Iterable<String> values,
) => [
  ...rules.where((rule) => rule.type != type),
  for (final value in values) SplitTunnelRule(type: type, value: value),
];
