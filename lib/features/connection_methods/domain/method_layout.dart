import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_block_reorder.dart';
import 'package:defyx_vpn/features/connection_methods/domain/plan_grouping.dart'
    as plan_grouping;
import 'package:defyx_vpn/features/connection_methods/domain/rewards_ordering.dart'
    as rewards_ordering;
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';

abstract class MethodLayout {
  static String sectionKey(MethodSection section) => 'section:${section.name}';
  static String planKey(String planId) => 'plan:$planId';

  /// Whether DXcore should try [item]: switched on, not expired, and its plan
  /// isn't switched off.
  static bool isActive(
    SettingsItem item,
    Set<String> disabledPlans,
    DateTime now,
  ) =>
      item.isEnabled &&
      !item.isExpiredAt(now) &&
      !(item.planId != null && disabledPlans.contains(item.planId));

  /// The methods grouped into sections, then plans, keeping their order inside
  /// each. Sections without methods are left out.
  static List<MethodSectionGroup> sections(Iterable<SettingsItem> items) {
    final bySection = {
      for (final section in MethodSection.values) section: <SettingsItem>[],
    };
    for (final item in _byOrder(items)) {
      bySection[item.section]!.add(item);
    }
    return [
      for (final section in MethodSection.values)
        if (bySection[section]!.isNotEmpty)
          MethodSectionGroup(section, _blocks(bySection[section]!)),
    ];
  }

  /// The method of [planItems] named just like their plan: the plan's own
  /// config, next to its locations or SOS backup.
  static SettingsItem? planMain(List<SettingsItem> planItems) {
    for (final item in planItems) {
      final planName = item.planName?.trim().toLowerCase();
      if (!item.isSos &&
          planName != null &&
          item.title.trim().toLowerCase() == planName) {
        return item;
      }
    }
    return null;
  }

  /// The plans in [disabledPlans] that still have several methods in
  /// [items]; a plan's switch only shows while it does.
  static List<String> liveDisabledPlans(
    Iterable<SettingsItem> items,
    Iterable<String> disabledPlans,
  ) {
    final plans = multiLocationPlans(items);
    return [
      for (final planId in disabledPlans)
        if (plans.contains(planId)) planId,
    ];
  }

  /// Plans with more than one location, by id.
  static Set<String> multiLocationPlans(Iterable<SettingsItem> items) {
    final counts = <String, int>{};
    for (final item in items) {
      final planId = item.planId;
      if (planId != null) counts[planId] = (counts[planId] ?? 0) + 1;
    }
    return {
      for (final entry in counts.entries)
        if (entry.value > 1) entry.key,
    };
  }

  /// [items] in section and plan order, numbered 0, 1, 2… A plan sits where
  /// its first location was.
  static List<SettingsItem> normalize(List<SettingsItem> items) {
    final ordered = [for (final section in sections(items)) ...section.items];
    return [
      for (var i = 0; i < ordered.length; i++)
        ordered[i].copyWith(sortOrder: i),
    ];
  }

  /// Where a method that just appeared in the flowline goes in [ordered]:
  /// after its plan's other locations; for a newly bought plan, before the
  /// paid methods already there; for a reward, by its end date, soonest first;
  /// otherwise at the end.
  static int insertIndex(
    List<SettingsItem> ordered,
    SettingsItem item, {
    required int newPaidCount,
  }) {
    final planId = item.planId;
    if (planId != null) {
      final planEnd = ordered.lastIndexWhere((other) => other.planId == planId);
      if (planEnd >= 0) return planEnd + 1;
    }
    switch (item.section) {
      case MethodSection.premium:
      case MethodSection.market:
        return newPaidCount;
      case MethodSection.rewards:
        final ends = item.expiresAt;
        if (ends == null) return ordered.length;
        final later = ordered.indexWhere(
          (other) =>
              other.section == MethodSection.rewards &&
              (other.expiresAt == null || other.expiresAt!.isAfter(ends)),
        );
        return later >= 0 ? later : ordered.length;
      case MethodSection.builtIn:
        return ordered.length;
    }
  }

  /// Moves `blocks[oldIndex]` so it ends up at [newIndex]; see
  /// [reorderMethodBlocks].
  static List<SettingsItem> reorderBlocks(
    List<SettingsItem> items,
    List<List<String>> blocks,
    int oldIndex,
    int newIndex,
  ) => reorderMethodBlocks(items, blocks, oldIndex, newIndex);

  /// Finds plans from method names; see [groupPlansByName] in plan_grouping.
  static List<SettingsItem> groupPlansByName(List<SettingsItem> items) =>
      plan_grouping.groupPlansByName(items);

  /// Rewards sorted by end date; see [rewardsBySoonestEnd] in
  /// rewards_ordering.
  static List<SettingsItem> rewardsBySoonestEnd(List<SettingsItem> items) =>
      rewards_ordering.rewardsBySoonestEnd(items);

  /// [items] sorted by sortOrder; ties keep their order.
  static List<SettingsItem> _byOrder(Iterable<SettingsItem> items) {
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final byOrder = (a.$2.sortOrder ?? 0).compareTo(b.$2.sortOrder ?? 0);
        return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
      });
    return [for (final entry in indexed) entry.$2];
  }

  static List<MethodBlock> _blocks(List<SettingsItem> items) {
    final plans = multiLocationPlans(items);
    final planItems = <String, List<SettingsItem>>{};
    for (final item in items) {
      if (plans.contains(item.planId)) {
        planItems.putIfAbsent(item.planId!, () => []).add(item);
      }
    }
    final blocks = <MethodBlock>[];
    for (final item in items) {
      final planId = item.planId;
      if (planId != null && plans.contains(planId)) {
        if (planItems[planId]!.first.id == item.id) {
          blocks.add(
            MethodBlock(
              key: planKey(planId),
              planId: planId,
              items: planItems[planId]!,
            ),
          );
        }
      } else {
        blocks.add(MethodBlock(key: item.id, items: [item]));
      }
    }
    return blocks;
  }
}
