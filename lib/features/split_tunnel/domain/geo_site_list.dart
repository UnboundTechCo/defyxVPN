import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';

/// One country's sites that skip the tunnel when the user picks it, as the
/// backend lists them (domains, IP addresses and CIDR ranges).
class GeoSiteList {
  /// ISO 3166-1 alpha-2, lowercase: `ir`.
  final String countryCode;

  /// The English name.
  final String name;

  /// The name in the country's own language; may be empty.
  final String nativeName;

  final List<String> addresses;

  const GeoSiteList({
    required this.countryCode,
    required this.name,
    this.nativeName = '',
    this.addresses = const [],
  });

  static const int _regionalIndicatorA = 0x1F1E6;
  static const int _letterA = 0x41;
  static final RegExp _countryCode = RegExp(r'^[a-z]{2}$');

  /// The name its people read: the country's own, else the English one.
  String get displayName => nativeName.isEmpty ? name : nativeName;

  /// The flag emoji drawn from [countryCode], or '' when it is not one.
  String get flag => _countryCode.hasMatch(countryCode)
      ? String.fromCharCodes([
          for (final unit in countryCode.toUpperCase().codeUnits)
            _regionalIndicatorA + unit - _letterA,
        ])
      : '';

  /// The split tunnel rules of [addresses]; ones the app can't read are
  /// left out.
  List<SplitTunnelRule> get rules => [
    for (final address in addresses) ?_ruleOf(address),
  ];

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return needle.isEmpty ||
        countryCode == needle ||
        name.toLowerCase().contains(needle) ||
        nativeName.toLowerCase().contains(needle);
  }

  static SplitTunnelRule? _ruleOf(String address) {
    for (final type in SplitTunnelRuleType.values) {
      final value = SplitTunnelRule.normalize(type, address);
      if (value != null) return SplitTunnelRule(type: type, value: value);
    }
    return null;
  }

  factory GeoSiteList.fromJson(Map<String, dynamic> json) => GeoSiteList(
    countryCode: (json['country_code'] as String? ?? '').toLowerCase(),
    name: json['name'] as String? ?? '',
    nativeName: json['native_name'] as String? ?? '',
    addresses: [
      for (final address in json['addresses'] as List<dynamic>? ?? const [])
        if (address is String) address,
    ],
  );

  Map<String, dynamic> toJson() => {
    'country_code': countryCode,
    'name': name,
    'native_name': nativeName,
    'addresses': addresses,
  };
}

/// [config] as the tunnel takes it: while it excludes, the sites of the
/// country the user picked are excluded too.
SplitTunnelConfig withGeoSites(
  SplitTunnelConfig config,
  Iterable<GeoSiteList> lists,
) {
  if (!config.excludesGeoSite) return config;
  final picked = lists.where((list) => list.countryCode == config.geoSite);
  return picked.isEmpty ? config : config.withExtraRules(picked.first.rules);
}
