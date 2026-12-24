import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_merger.dart';
import 'package:defyx_vpn/features/connection_methods/domain/built_in_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_test/flutter_test.dart';

const _flowline = [
  {'label': 'Gold', 'enabled': true, 'kind': 'premium'},
  {'label': 'Silver', 'enabled': true, 'kind': 'premium'},
  {'label': 'A', 'enabled': true},
  {'label': 'B', 'enabled': true},
  {'label': 'C', 'enabled': true},
];

/// The group moved as the settings do it: [title] to [place] in its section.
SettingsGroup _moved(SettingsGroup group, String title, int place) {
  final section = MethodLayout.sections(
    splitNavigation(group.items).methods,
  ).firstWhere((s) => s.items.any((item) => item.title == title));
  final from = section.blocks.indexWhere(
    (block) => block.items.any((item) => item.title == title),
  );
  return withBlockMoved(
    group,
    [for (final block in section.blocks) block.itemIds],
    from,
    place,
  )!;
}

/// [group] as a version saved it that didn't note who sorted.
SettingsGroup _olderSave(SettingsGroup group, {bool numbered = true}) {
  final json = group.toJson()..remove('builtInSorted');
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

void main() {
  final text = SettingsText();
  final fresh = defaultConnectionMethodGroup(_flowline, text, null);
  SettingsGroup synced(SettingsGroup saved, [List<dynamic>? flowline]) =>
      syncedConnectionMethodGroup(saved, flowline ?? _flowline, text);

  test('only moving a built-in method makes their order the user\'s', () {
    expect(fresh.builtInSorted, isFalse);
    final paidMoved = _moved(fresh, 'Silver', 0);
    expect(paidMoved.builtInSorted, isFalse);
    expect(_moved(paidMoved, 'C', 0).builtInSorted, isTrue);
  });

  test('it is saved, kept in step with the flowline, and reset', () {
    final sorted = _moved(fresh, 'C', 0);
    final loaded = SettingsGroup.fromJson(sorted.toJson());
    expect(loaded.builtInSorted, isTrue);
    expect(synced(loaded).builtInSorted, isTrue);
    expect(synced(fresh).builtInSorted, isFalse);
    // Moved back by hand it is still the user's order.
    expect(_moved(sorted, 'C', 2).builtInSorted, isTrue);
    expect(
      defaultConnectionMethodGroup(_flowline, text, sorted).builtInSorted,
      isFalse,
    );
  });

  test('other groups save nothing about it', () {
    final other = fresh.toJson()..remove('builtInSorted');
    expect(
      SettingsGroup.fromJson(other).toJson(),
      isNot(contains('builtInSorted')),
    );
  });

  group('settings an older version saved', () {
    test('say so by the places in the ids', () {
      expect(synced(_olderSave(fresh)).builtInSorted, isFalse);
      expect(
        synced(_olderSave(_moved(fresh, 'Silver', 0))).builtInSorted,
        isFalse,
      );
      for (final (title, place) in [('C', 0), ('A', 1), ('B', 2)]) {
        expect(
          synced(_olderSave(_moved(fresh, title, place))).builtInSorted,
          isTrue,
          reason: '$title to $place',
        );
      }
    });

    test('count as unsorted when only the flowline changed', () {
      final paid = _flowline.sublist(0, 2);
      // Another order now, and D is new.
      final flowline = [
        ...paid,
        for (final label in ['C', 'A', 'B', 'D'])
          {'label': label, 'enabled': true},
      ];
      expect(synced(_olderSave(fresh), flowline).builtInSorted, isFalse);
      expect(
        synced(_olderSave(_moved(fresh, 'B', 0)), flowline).builtInSorted,
        isTrue,
      );
    });

    test('count as sorted when the places prove nothing', () {
      // Signed out, B gone and D new: D's place is before C's though nobody
      // moved it, just as if the user had moved C up.
      final flowline = [
        for (final label in ['D', 'C', 'A']) {'label': label, 'enabled': true},
      ];
      expect(synced(_olderSave(fresh), flowline).builtInSorted, isTrue);
    });

    test('with ids without a place go by the flowline\'s order', () {
      final sorted = _moved(fresh, 'C', 0);
      expect(synced(_olderSave(fresh, numbered: false)).builtInSorted, isFalse);
      expect(synced(_olderSave(sorted, numbered: false)).builtInSorted, isTrue);
    });
  });

  test('a title that ends in a number is no place', () {
    final methods = defaultConnectionMethods([
      {'label': 'Xray 9', 'enabled': true},
      {'label': 'Xray 1', 'enabled': true},
    ]);
    expect([for (final item in methods) item.id], ['Xray 90', 'Xray 11']);
    expect(builtInSeemSorted(methods, methods.reversed.toList()), isFalse);
    expect(builtInSeemSorted(methods.reversed.toList(), methods), isTrue);
  });
}
