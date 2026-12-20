import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_merger.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/application/settings_localizer.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/application/static_settings_groups.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

const _flowline = [
  {'label': 'A', 'enabled': true},
  {'label': 'B', 'enabled': true},
];

SettingsGroup _methods(List<SettingsItem> items) => SettingsGroup(
  id: SettingsGroupId.connectionMethod,
  title: 'M',
  items: items,
  isDraggable: true,
);

List<String> _titles(Iterable<SettingsItem> items) => [
  for (final item in items) '${item.title}:${item.isEnabled}',
];

void main() {
  final text = SettingsText();

  test('default methods follow the flowline order', () {
    expect(_titles(defaultConnectionMethods(_flowline)), ['A:true', 'B:true']);
  });

  test('merge keeps saved order and switches, adds new, drops gone', () {
    final saved = [
      for (final item in defaultConnectionMethods(_flowline).reversed)
        item.copyWith(isEnabled: item.title == 'A', sortOrder: 0),
    ];
    final merged = mergeWithFlowline(saved, [
      {'label': 'B', 'enabled': true},
      {'label': 'C', 'enabled': true},
    ]);
    expect(_titles(merged), ['B:false', 'C:true']);
  });

  test('the synced group keeps navigation rows after the methods', () {
    final group = defaultConnectionMethodGroup(_flowline, text, null);
    final synced = syncedConnectionMethodGroup(group, _flowline, text);
    final parts = splitNavigation(synced.items);
    expect(_titles(parts.methods), ['A:true', 'B:true']);
    expect(synced.items.sublist(parts.methods.length), parts.navigation);
  });

  test('signed out with every free method off, the defaults are on again', () {
    final flowline = [
      ..._flowline,
      {'label': 'C', 'enabled': false},
      {'label': 'Gold', 'enabled': true, 'kind': 'premium', 'isPremium': true},
    ];
    final signedIn = _methods([
      for (final item in defaultConnectionMethods(flowline))
        item.copyWith(isEnabled: item.title == 'Gold'),
    ]);
    expect(_titles(activeConnectionMethods(signedIn)), ['Gold:true']);

    final signedOut = syncedConnectionMethodGroup(signedIn, _flowline, text);
    expect(_titles(splitNavigation(signedOut.items).methods), [
      'A:true',
      'B:true',
    ]);

    final withC = syncedConnectionMethodGroup(
      signedIn,
      flowline.sublist(0, 3),
      text,
    );
    expect(_titles(splitNavigation(withC.items).methods), [
      'A:true',
      'B:true',
      'C:false',
    ]);
  });

  test('switches that leave a method to try stay as the user set them', () {
    final saved = _methods([
      for (final item in defaultConnectionMethods(_flowline))
        item.copyWith(isEnabled: item.title == 'B'),
    ]);
    final synced = syncedConnectionMethodGroup(saved, _flowline, text);
    expect(_titles(splitNavigation(synced.items).methods), [
      'A:false',
      'B:true',
    ]);
  });

  test('the default group keeps which sections were open', () {
    final saved = _methods(const []).copyWith(expanded: {'free': false});
    expect(defaultConnectionMethodGroup([], text, saved).expanded, {
      'free': false,
    });
  });

  test('toggling an item and refusing to switch every method off', () {
    final group = _methods(defaultConnectionMethods(_flowline));
    final aOff = withItemToggled(group, group.items.first.id, DateTime.now())!;
    expect(_titles(aOff.items), ['A:false', 'B:true']);
    expect(keepsAMethodOn(aOff), isTrue);
    expect(_titles(activeConnectionMethods(aOff)), ['B:true']);

    final allOff = withItemToggled(aOff, aOff.items.last.id, DateTime.now())!;
    expect(keepsAMethodOn(allOff), isFalse);
    expect(keepsAMethodOn(allOff.copyWith(id: 'other')), isTrue);
  });

  test('plan toggle ignores single methods; a no-op move is null', () {
    final group = _methods(defaultConnectionMethods(_flowline));
    expect(withPlanToggled(group, 'nope'), isNull);
    final blocks = [
      for (final item in group.items) [item.id],
    ];
    expect(withBlockMoved(group, blocks, 0, 0), isNull);
    final moved = withBlockMoved(group, blocks, 0, 1)!;
    expect(_titles(activeConnectionMethods(moved)), ['B:true', 'A:true']);
  });

  test('static groups rebuild traffic control and drop privacy', () {
    final groups = withStaticGroups({
      'privacy': _methods(const []).copyWith(id: 'privacy'),
    }, text);
    expect(groups.keys, [SettingsGroupId.trafficControl]);
    expect(groups[SettingsGroupId.trafficControl]!.title, text.escapeModeTitle);
    expect(
      trafficSwitchOn(
        groups[SettingsGroupId.trafficControl],
        SettingsItemId.killSwitch,
      ),
      isFalse,
    );
  });

  test('localizing renames known groups and leaves others alone', () {
    final other = _methods(const []).copyWith(id: 'x', title: 'X');
    final groups = localizedSettingsGroups({
      'x': other,
      SettingsGroupId.connectionMethod: _methods(const []),
    }, text);
    expect(groups['x'], same(other));
    expect(
      groups[SettingsGroupId.connectionMethod]!.title,
      text.connectionMethodTitle,
    );
  });
}
