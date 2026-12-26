import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Which method or country goes first in a list its user never sorted: the
/// one that connects best (`SettingsGroup.bestMethods`). The lists are the
/// built-in methods and the countries of each plan; the plans and sections
/// themselves keep their places.
abstract class BestFirst {
  /// The lists among [methods].
  static List<List<SettingsItem>> lists(Iterable<SettingsItem> methods) => [
    for (final section in MethodLayout.sections(methods))
      if (section.section == MethodSection.builtIn)
        section.items.toList()
      else
        for (final block in section.blocks)
          if (block.isPlan) block.items,
  ];

  /// The one of [rows], a list of [group], that connects best. Null when
  /// the user sorted the list, or none of its rows is known to connect
  /// well. Null too when the best is a plan's SOS backup, which never moves
  /// ahead of the countries by itself.
  static SettingsItem? of(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) {
    if (_isUsersOrder(group, rows.first)) return null;
    final disabledPlans = group.disabledPlans.toSet();
    for (final title in group.bestMethods) {
      for (final row in rows) {
        if (row.title != title) continue;
        if (!MethodLayout.isActive(row, disabledPlans, now)) continue;
        return row.isSos ? null : row;
      }
    }
    return null;
  }

  /// Whether [rows], a list of [group], is sorted that way.
  static bool isSorted(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) => rows.length > 1 && of(group, rows, now)?.id == rows.first.id;

  /// Until settings an older version saved are synced, nobody knows whether
  /// the user sorted a list, so it counts as theirs.
  static bool _isUsersOrder(SettingsGroup group, SettingsItem row) =>
      row.section == MethodSection.builtIn
      ? group.builtInSorted ?? true
      : group.sortedPlans?.contains(row.planId) ?? true;
}
