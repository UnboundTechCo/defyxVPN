import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// A plan of the signed-in account.
class AccountPlan {
  const AccountPlan({
    required this.key,
    required this.name,
    this.subscriptionId,
    this.expiresAt,
    this.locations = 0,
  });

  /// Tells the account's plans apart.
  final String key;
  final String name;

  /// The plan's subscription on the server, which knows its usage; null when
  /// the flowline doesn't name it.
  final int? subscriptionId;
  final DateTime? expiresAt;

  /// The countries it connects through; 0 when the flowline names none.
  final int locations;

  bool isActiveAt(DateTime now) => expiresAt?.isAfter(now) ?? true;
}

/// The plans behind [methods], in the order the connection methods show them.
List<AccountPlan> accountPlansOf(Iterable<SettingsItem> methods) {
  final byPlan = <String, List<SettingsItem>>{};
  for (final section in MethodLayout.sections(methods)) {
    for (final method in section.items) {
      final key = _planKey(method);
      if (key != null) (byPlan[key] ??= []).add(method);
    }
  }
  return [
    for (final MapEntry(:key, value: methods) in byPlan.entries)
      _plan(key, methods),
  ];
}

/// Bought methods from before plan ids are a plan each; free built-in ones
/// belong to none.
String? _planKey(SettingsItem method) =>
    method.planId ??
    switch (method.section) {
      MethodSection.premium || MethodSection.market => 'method:${method.id}',
      MethodSection.builtIn || MethodSection.rewards => null,
    };

AccountPlan _plan(String key, List<SettingsItem> methods) {
  final first = methods.first;
  return AccountPlan(
    key: key,
    name: first.planName ?? first.title,
    subscriptionId: int.tryParse(first.planId ?? ''),
    expiresAt: methods.map((method) => method.expiresAt).nonNulls.firstOrNull,
    locations: {
      for (final method in methods)
        if (!method.isSos) ?method.country,
    }.length,
  );
}
