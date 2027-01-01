import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/application/flowline_item_factory.dart';

/// [methods] without those that belong to an account: premium, market and
/// rewards. Only built-in methods are left, sorted as [MethodSectionOf] does.
List<dynamic> withoutAccountMethods(List<dynamic> methods) => [
  for (final method in methods)
    if (!_isAccountMethod(method)) method,
];

/// Only the premium, market and reward methods of [methods].
List<Map<String, dynamic>> accountMethodsOf(List<dynamic> methods) => [
  for (final method in methods)
    if (method is Map<String, dynamic> && _isAccountMethod(method)) method,
];

bool _isAccountMethod(Object? method) =>
    method is Map<String, dynamic> &&
    FlowlineItemFactory.fromFlow(method, sortOrder: 0).section !=
        MethodSection.builtIn;
