import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

// Shared by the tests of how the methods and countries are sorted.

/// A Premium plan in three countries with its SOS backup, a second one in
/// two, and three built-in methods, the last one off.
final sortedMethodsFlowline = <Map<String, Object>>[
  for (final country in ['DE', 'NL', 'US'])
    {
      'label': 'Gold $country',
      'enabled': true,
      'kind': 'premium',
      'planId': 'g',
      'planName': 'Gold',
      'country': country,
    },
  {
    'label': 'Gold sos',
    'enabled': true,
    'kind': 'premium',
    'planId': 'g',
    'planName': 'Gold',
    'sos': true,
  },
  for (final country in ['FI', 'SE'])
    {
      'label': 'Silver $country',
      'enabled': true,
      'kind': 'premium',
      'planId': 's',
      'planName': 'Silver',
      'country': country,
    },
  {'label': 'A', 'enabled': true},
  {'label': 'B', 'enabled': true},
  {'label': 'C', 'enabled': false},
];

/// The same, with the methods of the plan Gold named in [gold] alone, in
/// that order.
List<Map<String, Object>> flowlineWithGold(List<String> gold) => [
  for (final label in gold)
    sortedMethodsFlowline.firstWhere((flow) => flow['label'] == label),
  ...sortedMethodsFlowline.where((flow) => flow['planId'] != 'g'),
];

/// The titles of [group]'s methods in order.
List<String> methodTitles(SettingsGroup group) => [
  for (final item in MethodLayout.normalize(
    splitNavigation(group.items).methods,
  ))
    item.title,
];

/// [group] with the row [title] dragged to [place] in its list, as the
/// settings do it: a plan's country among its countries, anything else
/// among the methods and plans of its section.
SettingsGroup dragged(SettingsGroup group, String title, int place) {
  final (blocks, from) = _listWith(group, title);
  return withBlockMoved(group, blocks, from, place)!;
}

/// [group] with the whole plan [planId] dragged to [place] in its section.
SettingsGroup planDragged(SettingsGroup group, String planId, int place) {
  for (final section in _sections(group)) {
    final from = section.blocks.indexWhere((block) => block.planId == planId);
    if (from < 0) continue;
    final blocks = [for (final block in section.blocks) block.itemIds];
    return withBlockMoved(group, blocks, from, place)!;
  }
  throw StateError('no plan $planId');
}

/// [group] with the switch of the row [title] flipped.
SettingsGroup switched(SettingsGroup group, String title) {
  final row = group.items.firstWhere((item) => item.title == title);
  return withItemToggled(group, row.id, DateTime.now())!;
}

/// [group] as a version saved it that didn't note who sorted what. The
/// ids of the oldest ones aren't [numbered].
SettingsGroup olderSave(SettingsGroup group, {bool numbered = true}) {
  final json = group.toJson()
    ..remove('builtInSorted')
    ..remove('sortedPlans')
    ..remove('bestMethods')
    ..remove('fastest');
  final saved = SettingsGroup.fromJson(json);
  if (numbered) return saved;
  return saved.copyWith(
    items: [
      for (final item in saved.items)
        item.itemType == SettingsItemType.toggle
            ? item.copyWith(id: item.title)
            : item,
    ],
  );
}

List<MethodSectionGroup> _sections(SettingsGroup group) =>
    MethodLayout.sections(splitNavigation(group.items).methods);

/// The blocks of the list that [title] is in, and its place there.
(List<List<String>>, int) _listWith(SettingsGroup group, String title) {
  bool isRow(SettingsItem item) => item.title == title;
  for (final section in _sections(group)) {
    final at = section.blocks.indexWhere((block) => block.items.any(isRow));
    if (at < 0) continue;
    final block = section.blocks[at];
    if (!block.isPlan) {
      return ([for (final block in section.blocks) block.itemIds], at);
    }
    return (
      [
        for (final id in block.itemIds) [id],
      ],
      block.items.indexWhere(isRow),
    );
  }
  throw StateError('no method $title');
}
