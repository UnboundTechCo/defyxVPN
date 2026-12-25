import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

/// [group] with the switch [itemId] flipped, or null when it can't be: the
/// item's plan is off. Items that are locked or expired stay as they are.
/// Switching off the last method of a plan switches the plan off too.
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
  final toggled = group.copyWith(
    items: group.items.map((item) {
      if (item.id == itemId && item.isAccessible && !item.isExpiredAt(now)) {
        return item.copyWith(isEnabled: !item.isEnabled);
      }
      return item;
    }).toList(),
  );
  final planId = target?.planId;
  if (planId == null || _hasMethodOn(toggled, planId)) return toggled;
  if (!MethodLayout.multiLocationPlans(toggled.items).contains(planId)) {
    return toggled;
  }
  return toggled.copyWith(disabledPlans: [...toggled.disabledPlans, planId]);
}

/// [group] with the plan [planId] switched, or null when it isn't a plan
/// with several methods. Switched on with all of its methods off, they are
/// all on again, so the plan has something to try.
SettingsGroup? withPlanToggled(
  SettingsGroup group,
  String planId, [
  DateTime? now,
]) {
  if (!MethodLayout.multiLocationPlans(group.items).contains(planId)) {
    return null;
  }
  final disabled = group.disabledPlans.toSet();
  if (!disabled.remove(planId)) {
    disabled.add(planId);
    return group.copyWith(disabledPlans: disabled.toList());
  }
  final at = now ?? DateTime.now();
  final switched = group.copyWith(disabledPlans: disabled.toList());
  if (_hasMethodOn(switched, planId)) return switched;
  return switched.copyWith(
    items: [
      for (final item in switched.items)
        item.planId == planId && item.isAccessible && !item.isExpiredAt(at)
            ? item.copyWith(isEnabled: true)
            : item,
    ],
  );
}

bool _hasMethodOn(SettingsGroup group, String planId) =>
    group.items.any((item) => item.planId == planId && item.isEnabled);

/// [group] with one block moved from [oldIndex] to [newIndex], or null
/// when nothing moves. Navigation rows stay at the end. Moving a built-in
/// method makes their order the user's.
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
  final movesBuiltIn = parts.methods.any(
    (item) =>
        item.section == MethodSection.builtIn &&
        blocks[oldIndex].contains(item.id),
  );
  return group.copyWith(
    items: [...reordered, ...parts.navigation],
    builtInSorted: movesBuiltIn ? true : null,
  );
}

/// False when [group] is the connection methods and none would be left
/// for DXcore to try.
bool keepsAMethodOn(SettingsGroup group) =>
    group.id != SettingsGroupId.connectionMethod ||
    activeConnectionMethods(group).isNotEmpty;
