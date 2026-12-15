import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_fixtures.dart';

// The method-section tests' shared helpers, by the names the tests use.
const _item = methodItem;

void main() {
  group('MethodSection', () {
    test('comes from kind, and from isPremium/isMarket without one', () {
      expect(_item('a', kind: 'premium').section, MethodSection.premium);
      expect(_item('a', kind: 'market').section, MethodSection.market);
      expect(_item('a', kind: 'builtin').section, MethodSection.builtIn);
      for (final reward in ['invite', 'trial', 'queue', 'gift', 'new_one']) {
        expect(_item('a', kind: reward).section, MethodSection.rewards);
      }
      expect(_item('a', isPremium: true).section, MethodSection.premium);
      expect(_item('a', isMarket: true).section, MethodSection.market);
      expect(_item('a').section, MethodSection.builtIn);
    });
  });

  group('MethodLayout.sections', () {
    test('orders sections and leaves out empty ones', () {
      final sections = MethodLayout.sections([
        _item('reward', order: 0, kind: 'gift'),
        _item('builtin', order: 1),
        _item('premium', order: 2, kind: 'premium'),
      ]);
      expect(
        [for (final s in sections) s.section],
        [MethodSection.premium, MethodSection.builtIn, MethodSection.rewards],
      );
    });

    test('groups a plan\'s locations into one block at its first one', () {
      final sections = MethodLayout.sections([
        _item('solo', order: 0, kind: 'premium'),
        _item('gold de', order: 1, kind: 'premium', planId: 'g'),
        _item('other', order: 2, kind: 'premium', planId: 'x'),
        _item('gold nl', order: 3, kind: 'premium', planId: 'g'),
      ]);
      final blocks = sections.single.blocks;
      expect([for (final b in blocks) b.key], ['solo', 'plan:g', 'other']);
      expect(blocks[1].itemIds, ['gold de', 'gold nl']);
      // A plan with one location is an ordinary row.
      expect(blocks[2].isPlan, isFalse);
    });
  });

  group('MethodLayout.groupPlansByName', () {
    Map<String, SettingsItem> grouped(List<SettingsItem> items) => {
      for (final item in MethodLayout.groupPlansByName(items)) item.id: item,
    };

    test('a plan\'s SOS method names it; its locations join it', () {
      final items = grouped([
        _item('Gold DE', isPremium: true),
        _item('Gold NL', isPremium: true),
        _item('Gold SOS', isPremium: true),
      ]);
      expect({for (final i in items.values) i.planId}, {'name:premium:Gold'});
      expect(items['Gold DE']!.planName, 'Gold');
      expect(items['Gold DE']!.country, 'DE');
      expect(items['Gold SOS']!.isSos, isTrue);
      expect(items['Gold SOS']!.country, isNull);
    });

    test('the longest plan name wins, and locations may have spaces', () {
      final items = grouped([
        _item('Gold Plus United States', isPremium: true),
        _item('Gold Plus SOS', isPremium: true),
        _item('Gold DE', isPremium: true),
        _item('Gold sos', isPremium: true),
      ]);
      expect(items['Gold Plus United States']!.planName, 'Gold Plus');
      expect(items['Gold Plus United States']!.country, 'United States');
      expect(items['Gold DE']!.planName, 'Gold');
    });

    test('a single-location plan groups with its SOS method', () {
      final items = grouped([
        _item('Silver', isMarket: true),
        _item('Silver sos', isMarket: true),
      ]);
      expect(items['Silver']!.planId, 'name:market:Silver');
      expect(items['Silver']!.country, isNull);
      expect(items['Silver sos']!.isSos, isTrue);
    });

    test('finds a plan\'s own config, which stays one of its methods', () {
      final items = MethodLayout.groupPlansByName([
        _item('Silver', isPremium: true),
        _item('Silver sos', isPremium: true),
        _item('Gold DE', isPremium: true),
        _item('Gold SOS', isPremium: true),
      ]);
      final blocks = MethodLayout.sections(items).single.blocks;
      expect(blocks[0].main?.id, 'Silver');
      expect(blocks[0].itemIds, ['Silver', 'Silver sos']);
      expect(blocks[1].main, isNull);
    });

    test('keeps switched-off plans only while they have several methods', () {
      final items = MethodLayout.groupPlansByName([
        _item('Silver', isPremium: true),
        _item('Silver sos', isPremium: true),
      ]);
      expect(
        MethodLayout.liveDisabledPlans(items, ['name:premium:Silver', 'gone']),
        ['name:premium:Silver'],
      );
    });

    test('leaves alone methods without an SOS sibling, built-in methods, '
        'and plans the flowline already names', () {
      final items = grouped([
        _item('Bronze DE', isPremium: true),
        _item('Bronze NL', isPremium: true),
        _item('Warp'),
        _item('Warp SOS'),
        _item('Gold DE', isPremium: true, planId: '7'),
        _item('Gold SOS', isPremium: true, planId: '7'),
      ]);
      expect(items['Bronze DE']!.planId, isNull);
      expect(items['Warp']!.planId, isNull);
      expect(items['Gold DE']!.planId, '7');
      expect(items['Gold DE']!.country, isNull);
    });
  });

  group('MethodLayout.reorderBlocks', () {
    test('moves a plan with its locations and leaves other sections', () {
      final items = MethodLayout.normalize([
        _item('solo', kind: 'premium'),
        _item('gold de', kind: 'premium', planId: 'g'),
        _item('gold nl', kind: 'premium', planId: 'g'),
        _item('builtin'),
      ]);
      final blocks = [
        ['solo'],
        ['gold de', 'gold nl'],
      ];
      final moved = MethodLayout.reorderBlocks(items, blocks, 1, 0);
      final order = [
        for (final item in [
          ...moved,
        ]..sort((a, b) => a.sortOrder!.compareTo(b.sortOrder!)))
          item.id,
      ];
      expect(order, ['gold de', 'gold nl', 'solo', 'builtin']);
    });

    test('returns the same list when nothing moves', () {
      final items = [_item('a', order: 0), _item('b', order: 1)];
      final blocks = [
        ['a'],
        ['b'],
      ];
      expect(
        identical(MethodLayout.reorderBlocks(items, blocks, 0, 0), items),
        isTrue,
      );
      expect(
        identical(MethodLayout.reorderBlocks(items, blocks, 0, 5), items),
        isTrue,
      );
    });
  });
}
