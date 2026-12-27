import 'package:defyx_vpn/features/connection_methods/domain/best_first.dart';
import 'package:defyx_vpn/features/connection_methods/domain/fastest_first.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/connection_methods/domain/users_order.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/foundation.dart';

/// How the app sorts the lists its user never sorted: the built-in methods,
/// and the countries of each plan. The plans and sections themselves keep
/// their places.
abstract class AppsOrder {
  /// The lists among [methods].
  static List<List<SettingsItem>> lists(Iterable<SettingsItem> methods) => [
    for (final section in MethodLayout.sections(methods))
      if (section.section == MethodSection.builtIn)
        section.items.toList()
      else
        for (final block in section.blocks)
          if (block.isPlan) block.items,
  ];

  /// [rows], a list of [group], in the app's order. Null when the user
  /// sorted the list, or there is nothing to sort it by.
  static List<SettingsItem>? of(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) {
    if (rows.length < 2 || isUsersList(group, rows.first)) return null;
    return rows.first.section == MethodSection.builtIn
        ? BestFirst.sorted(group, rows, now)
        : FastestFirst.sorted(group, rows, now);
  }

  /// Whether [rows], a list of [group], is in the app's order.
  static bool isSorted(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) => listEquals(of(group, rows, now), rows);
}
