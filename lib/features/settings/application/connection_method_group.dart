import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_merger.dart';
import 'package:defyx_vpn/features/connection_methods/domain/best_first.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/users_order.dart';
import 'package:defyx_vpn/features/settings/application/settings_factory.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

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

/// The connection method group for [flowline] alone, with what connects best
/// first in each list as far as [saved] knows it. Keeps which sections
/// [saved] had open: that is a view choice, not a setting to reset.
SettingsGroup defaultConnectionMethodGroup(
  List<dynamic> flowline,
  SettingsText text,
  SettingsGroup? saved,
) {
  final group =
      SettingsFactory.createConnectionMethodGroup(
        title: text.connectionMethodTitle,
        connectionItems: defaultConnectionMethods(flowline),
        destinationTitle: text.destinationTitle,
      ).copyWith(
        expanded: saved?.expanded,
        builtInSorted: false,
        sortedPlans: const [],
        bestMethods: saved?.bestMethods,
      );
  return withBestFirst(group, DateTime.now()) ?? group;
}

/// [group] with what connects best first in each list the user never sorted
/// (BestFirst), or null when nothing moves.
SettingsGroup? withBestFirst(SettingsGroup group, DateTime now) {
  final parts = splitNavigation(group.items);
  var methods = parts.methods;
  for (final rows in BestFirst.lists(parts.methods)) {
    final best = BestFirst.of(group, rows, now);
    if (best == null) continue;
    methods = MethodLayout.reorderBlocks(
      methods,
      [
        for (final row in rows) [row.id],
      ],
      rows.indexOf(best),
      0,
    );
  }
  if (identical(methods, parts.methods)) return null;
  return group.copyWith(items: [...methods, ...parts.navigation]);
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
