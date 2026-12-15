import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// [group] with the switch [itemId] flipped, or null when it can't be: the
/// item's plan is off. Items that are locked or expired stay as they are.
SettingsGroup? withItemToggled(
  SettingsGroup group,
  String itemId,
  DateTime now,
) {
  final target = group.items.where((item) => item.id == itemId).firstOrNull;
  // A plan's methods follow its switch while it's off.
  if (target != null && group.disabledPlans.contains(target.planId)) {
    return null;
  }
  return group.copyWith(
    items: group.items.map((item) {
      if (item.id == itemId && item.isAccessible && !item.isExpiredAt(now)) {
        return item.copyWith(isEnabled: !item.isEnabled);
      }
      return item;
    }).toList(),
  );
}

/// [group] with the plan [planId] switched, or null when it isn't a plan
/// with several methods.
SettingsGroup? withPlanToggled(SettingsGroup group, String planId) {
  if (!MethodLayout.multiLocationPlans(group.items).contains(planId)) {
    return null;
  }
  final disabled = group.disabledPlans.toSet();
  if (!disabled.remove(planId)) disabled.add(planId);
  return group.copyWith(disabledPlans: disabled.toList());
}

/// [group] with one block moved from [oldIndex] to [newIndex], or null
/// when nothing moves. Navigation rows stay at the end.
SettingsGroup? withBlockMoved(
  SettingsGroup group,
  List<List<String>> blocks,
  int oldIndex,
  int newIndex,
) {
  final parts = splitNavigation(group.items);
  final reordered = MethodLayout.reorderBlocks(
    parts.methods,
    blocks,
    oldIndex,
    newIndex,
  );
  if (identical(reordered, parts.methods)) return null;
  return group.copyWith(items: [...reordered, ...parts.navigation]);
}

/// False when [group] is the connection methods and none would be left
/// for DXcore to try.
bool keepsAMethodOn(SettingsGroup group) =>
    group.id != SettingsGroupId.connectionMethod ||
    activeConnectionMethods(group).isNotEmpty;
