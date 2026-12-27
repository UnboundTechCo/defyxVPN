import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// The app's order of the built-in methods: the one that connects best first
/// (`SettingsGroup.bestMethods`), the others as they are.
abstract class BestFirst {
  /// [rows], the built-in methods of [group], in that order. Null when none
  /// of them is known to connect well.
  static List<SettingsItem>? sorted(
    SettingsGroup group,
    List<SettingsItem> rows,
    DateTime now,
  ) {
    for (final title in group.bestMethods) {
      for (final row in rows) {
        if (row.title != title) continue;
        if (!MethodLayout.isActive(row, const {}, now)) continue;
        return [row, ...rows.where((other) => other.id != row.id)];
      }
    }
    return null;
  }
}
