import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// What usage statistics and crash reports call the user's connection
/// methods. An account method's title is the name of the user's plan or of
/// the seller they bought it from, so it goes by its kind, the same one
/// DXcore's own events give it. The other methods go by their titles.
class ReportedMethods {
  const ReportedMethods(this._methods);

  static const premium = 'premium';
  static const market = 'market';

  /// A method that isn't (or is no longer) in the settings, so nobody can
  /// tell whether its title may be sent.
  static const unknown = 'unknown';

  /// No method is chosen: DXcore tries them all.
  static const auto = 'auto';

  final Iterable<SettingsItem> _methods;

  /// The method shown as [label], in any case; an empty label stays empty.
  String named(String label) {
    if (label.isEmpty) return label;
    final wanted = label.toLowerCase();
    for (final method in _methods) {
      if (method.title.toLowerCase() != wanted) continue;
      return _kind(method) ?? label;
    }
    return unknown;
  }

  /// All the methods, in order, each name once.
  String get all {
    final names = {
      for (final method in _methods) _kind(method) ?? method.title,
    };
    return names.isEmpty ? auto : names.join(',');
  }

  static String? _kind(SettingsItem method) => switch (method.section) {
    MethodSection.builtIn => null,
    MethodSection.premium => premium,
    // DXcore knows a reward as a market method too.
    MethodSection.market || MethodSection.rewards => market,
  };
}
