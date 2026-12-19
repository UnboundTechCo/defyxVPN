import 'package:defyx_vpn/features/connection_methods/domain/method_block_reorder.dart';
import 'package:defyx_vpn/features/connection_methods/domain/plan_grouping.dart';
import 'package:defyx_vpn/features/connection_methods/domain/rewards_ordering.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

SettingsItem _item(
  String id, {
  String? title,
  int order = 0,
  String? kind,
  String? expireAt,
}) => SettingsItem(
  id: id,
  title: title ?? id,
  isEnabled: true,
  isAccessible: true,
  sortOrder: order,
  kind: kind,
  expireAt: expireAt,
);

List<String> _ids(List<SettingsItem> items) => [for (final i in items) i.id];

void main() {
  group('reorderMethodBlocks', () {
    final items = [
      _item('a', order: 0),
      _item('b', order: 1),
      _item('c', order: 2),
    ];

    test('moves a block and reuses the existing order numbers', () {
      final moved = reorderMethodBlocks(
        items,
        [
          ['a'],
          ['b'],
          ['c'],
        ],
        0,
        2,
      );
      expect(_ids(moved), ['b', 'c', 'a']);
      expect([for (final i in moved) i.sortOrder], [0, 1, 2]);
    });

    test('returns the same list for out-of-range or no-op moves', () {
      final blocks = [
        ['a'],
        ['b'],
      ];
      expect(reorderMethodBlocks(items, blocks, 0, 0), same(items));
      expect(reorderMethodBlocks(items, blocks, -1, 1), same(items));
      expect(reorderMethodBlocks(items, blocks, 0, 5), same(items));
    });

    test('returns the same list when a block names an unknown id', () {
      final blocks = [
        ['a'],
        ['missing'],
      ];
      expect(reorderMethodBlocks(items, blocks, 0, 1), same(items));
    });
  });

  group('groupPlansByName', () {
    test('groups paid methods under their SOS plan name', () {
      final grouped = groupPlansByName([
        _item('1', title: 'Gold Frankfurt', kind: 'premium'),
        _item('2', title: 'Gold SOS', kind: 'premium'),
        _item('3', title: 'Solo', kind: 'premium'),
      ]);
      expect(grouped[0].planId, 'name:premium:Gold');
      expect(grouped[0].country, 'Frankfurt');
      expect(grouped[1].planId, 'name:premium:Gold');
      expect(grouped[1].isSos, isTrue);
      expect(grouped[2].planId, isNull);
    });

    test('a lone SOS method stays a single row', () {
      final grouped = groupPlansByName([
        _item('1', title: 'Gold SOS', kind: 'premium'),
      ]);
      expect(grouped.single.planId, isNull);
    });

    test('built-in methods are never grouped', () {
      final grouped = groupPlansByName([
        _item('1', title: 'Free A', kind: 'builtin'),
        _item('2', title: 'Free SOS', kind: 'builtin'),
      ]);
      expect([for (final i in grouped) i.planId], [null, null]);
    });
  });

  group('rewardsBySoonestEnd', () {
    test('sorts only rewards, soonest first, undated last', () {
      final sorted = rewardsBySoonestEnd([
        _item('r-late', kind: 'gift', expireAt: '2030-02-01T00:00:00Z'),
        _item('builtin', kind: 'builtin'),
        _item('r-none', kind: 'invite'),
        _item('r-soon', kind: 'trial', expireAt: '2030-01-01T00:00:00Z'),
      ]);
      expect(_ids(sorted), ['r-soon', 'builtin', 'r-late', 'r-none']);
    });

    test('ties keep their original order', () {
      final sorted = rewardsBySoonestEnd([
        _item('x', kind: 'gift'),
        _item('y', kind: 'gift'),
      ]);
      expect(_ids(sorted), ['x', 'y']);
    });
  });
}
