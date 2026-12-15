import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/application/settings_factory.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// The connection methods for [flowline] alone, in their default order.
List<SettingsItem> defaultConnectionMethods(List<dynamic> flowline) {
  final flowItems = MethodLayout.rewardsBySoonestEnd(
    MethodLayout.groupPlansByName(SettingsFactory.flowlineToItems(flowline)),
  );
  return MethodLayout.normalize([
    for (var i = 0; i < flowItems.length; i++)
      flowItems[i].copyWith(sortOrder: i),
  ]);
}

/// Merges the user's saved methods with the current flowline: keeps their
/// order and switches, takes everything else from the flowline, drops
/// methods the flowline no longer has, and places new ones.
List<SettingsItem> mergeWithFlowline(
  List<SettingsItem> saved,
  List<Map<String, dynamic>> flowline,
) {
  // Each method as the flowline has it now, with plans found first so a
  // new location can join its plan.
  final seen = <String>{};
  final flowByLabel = {
    for (final item in MethodLayout.groupPlansByName(
      SettingsFactory.flowlineToItems([
        for (final flow in flowline)
          if (flow['label'] is String && seen.add(flow['label'] as String))
            flow,
      ]),
    ))
      item.title: item,
  };

  final ordered = <SettingsItem>[];
  final labels = <String>{};
  for (final item in [
    ...saved,
  ]..sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0))) {
    final current = flowByLabel[item.title];
    if (current == null || !labels.add(item.title)) continue;
    ordered.add(current.copyWith(id: item.id, isEnabled: item.isEnabled));
  }

  final ids = {for (final item in ordered) item.id};
  var newPaidCount = 0;
  for (final entry in flowByLabel.entries) {
    if (labels.contains(entry.key)) continue;
    var id = entry.key + ordered.length.toString();
    for (var n = ordered.length + 1; ids.contains(id); n++) {
      id = entry.key + n.toString();
    }
    ids.add(id);
    final item = entry.value.copyWith(id: id);
    final at = MethodLayout.insertIndex(
      ordered,
      item,
      newPaidCount: newPaidCount,
    );
    ordered.insert(at, item);
    final isPaid =
        item.section == MethodSection.premium ||
        item.section == MethodSection.market;
    if (isPaid && at <= newPaidCount) newPaidCount++;
  }

  return MethodLayout.normalize([
    for (var i = 0; i < ordered.length; i++) ordered[i].copyWith(sortOrder: i),
  ]);
}
