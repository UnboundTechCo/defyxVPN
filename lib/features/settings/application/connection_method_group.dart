import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_merger.dart';
import 'package:defyx_vpn/features/connection_methods/domain/apps_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_block_reorder.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/connection_methods/domain/users_order.dart';
import 'package:defyx_vpn/features/settings/application/settings_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/foundation.dart';

/// [items] split into connection methods and navigation rows.
({List<SettingsItem> methods, List<SettingsItem> navigation}) splitNavigation(
  List<SettingsItem> items,
) => (
  methods: items
      .where((item) => item.itemType != SettingsItemType.navigation)
      .toList(),
  navigation: items
      .where((item) => item.itemType == SettingsItemType.navigation)
      .toList(),
);

/// The connection method group for [flowline] alone, in the app's order: the
/// fastest country of each plan first, and what connects best first among the
/// built-in methods, as far as [saved] knows it. Keeps which sections [saved]
/// had open: that is a view choice, not a setting to reset.
SettingsGroup defaultConnectionMethodGroup(
  List<dynamic> flowline,
  SettingsText text,
  SettingsGroup? saved,
) {
  final methods = defaultConnectionMethods(flowline);
  final group =
      SettingsFactory.createConnectionMethodGroup(
        title: text.connectionMethodTitle,
        connectionItems: methods,
        destinationTitle: text.destinationTitle,
      ).copyWith(
        expanded: saved?.expanded,
        builtInSorted: false,
        sortedPlans: const [],
        bestMethods: saved?.bestMethods,
        fastest: _countriesOfPlans(methods),
      );
  return withAppsOrder(group, DateTime.now()) ?? group;
}

/// [group] with the lists the user never sorted in the app's order
/// (AppsOrder), or null when nothing moves.
SettingsGroup? withAppsOrder(SettingsGroup group, DateTime now) {
  final parts = splitNavigation(group.items);
  var methods = parts.methods;
  for (final rows in AppsOrder.lists(parts.methods)) {
    final sorted = AppsOrder.of(group, rows, now);
    if (sorted == null || listEquals(sorted, rows)) continue;
    methods = withRowsInOrder(methods, [for (final row in sorted) row.id]);
  }
  if (identical(methods, parts.methods)) return null;
  return group.copyWith(items: [...methods, ...parts.navigation]);
}

/// The titles of the countries of the plans among [methods].
List<String> _countriesOfPlans(List<SettingsItem> methods) {
  final plans = MethodLayout.multiLocationPlans(methods);
  return [
    for (final item in methods)
      if (!item.isSos && plans.contains(item.planId)) item.title,
  ];
}

/// The [saved] connection method group brought up to date with [flowline].
SettingsGroup syncedConnectionMethodGroup(
  SettingsGroup saved,
  List<dynamic> flowline,
  SettingsText text,
) {
  final parts = splitNavigation(saved.items);
  final navigationItems = parts.navigation;
  final methods = mergeWithFlowline(parts.methods, [
    for (final flow in flowline)
      if (flow is Map) Map<String, dynamic>.from(flow),
  ]);

  if (SettingsFactory.config.showDestination) {
    if (!navigationItems.any((item) => item.id == SettingsItemId.destination)) {
      navigationItems.add(
        SettingsFactory.createDestinationItem(title: text.destinationTitle),
      );
    }
  } else {
    navigationItems.removeWhere(
      (item) => item.id == SettingsItemId.destination,
    );
  }

  final byDefault = defaultConnectionMethods(flowline);
  final sortedPlans = saved.sortedPlans;
  final titles = {for (final item in methods) item.title};
  final synced = saved.copyWith(
    title: text.connectionMethodTitle,
    items: [...methods, ...navigationItems],
    disabledPlans: MethodLayout.livePlans(methods, saved.disabledPlans),
    builtInSorted: saved.builtInSorted ?? builtInSeemSorted(methods, byDefault),
    sortedPlans: sortedPlans == null
        ? plansThatSeemSorted(methods, byDefault)
        : MethodLayout.livePlans(methods, sortedPlans),
    bestMethods: saved.bestMethods.where(titles.contains).toList(),
    fastest: _countriesOfPlans(byDefault),
    failedAt: {
      for (final entry in saved.failedAt.entries)
        if (titles.contains(entry.key)) entry.key: entry.value,
    },
  );
  return withMethodsToTry(synced, flowline);
}

/// [group] as it is while it leaves DXcore a method to try. When it leaves
/// none, the methods [flowline] switches on by default are on again: say
/// every free method was off and Premium's are gone after signing out.
SettingsGroup withMethodsToTry(SettingsGroup group, List<dynamic> flowline) {
  if (activeConnectionMethods(group).isNotEmpty) return group;
  final onByDefault = {
    for (final item in defaultConnectionMethods(flowline))
      if (item.isEnabled) item.title,
  };
  return group.copyWith(
    items: [
      for (final item in group.items)
        item.itemType != SettingsItemType.navigation &&
                onByDefault.contains(item.title)
            ? item.copyWith(isEnabled: true)
            : item,
    ],
  );
}

/// The methods DXcore should try, in order.
List<SettingsItem> activeConnectionMethods(SettingsGroup group) {
  final now = DateTime.now();
  final disabledPlans = group.disabledPlans.toSet();
  return group.items
      .where(
        (item) =>
            item.itemType != SettingsItemType.navigation &&
            MethodLayout.isActive(item, disabledPlans, now),
      )
      .toList()
    ..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0));
}

/// Whether [group] has built-in methods and DXcore may try none of them.
bool builtInMethodsOff(SettingsGroup group) =>
    splitNavigation(group.items).methods.any(_isBuiltIn) &&
    !activeConnectionMethods(group).any(_isBuiltIn);

bool _isBuiltIn(SettingsItem item) => item.section == MethodSection.builtIn;
