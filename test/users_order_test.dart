// Which lists the user sorted: noted as they do, and for settings from
// before that was noted, told from the list itself.
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_merger.dart';
import 'package:defyx_vpn/features/connection_methods/domain/users_order.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sorted_methods.dart';

const _flowline = [
  {'label': 'Gold', 'enabled': true, 'kind': 'premium'},
  {'label': 'Silver', 'enabled': true, 'kind': 'premium'},
  {'label': 'A', 'enabled': true},
  {'label': 'B', 'enabled': true},
  {'label': 'C', 'enabled': true},
];

void main() {
  final text = SettingsText();
  final fresh = defaultConnectionMethodGroup(_flowline, text, null);
  SettingsGroup synced(SettingsGroup saved, [List<dynamic>? flowline]) =>
      syncedConnectionMethodGroup(saved, flowline ?? _flowline, text);

  test('only moving a built-in method makes their order the user\'s', () {
    expect(fresh.builtInSorted, isFalse);
    final paidMoved = dragged(fresh, 'Silver', 0);
    expect(paidMoved.builtInSorted, isFalse);
    expect(dragged(paidMoved, 'C', 0).builtInSorted, isTrue);
  });

  test('it is saved, kept in step with the flowline, and reset', () {
    final sorted = dragged(fresh, 'C', 0);
    final loaded = SettingsGroup.fromJson(sorted.toJson());
    expect(loaded.builtInSorted, isTrue);
    expect(synced(loaded).builtInSorted, isTrue);
    expect(synced(fresh).builtInSorted, isFalse);
    // Moved back by hand it is still the user's order.
    expect(dragged(sorted, 'C', 2).builtInSorted, isTrue);
    expect(
      defaultConnectionMethodGroup(_flowline, text, sorted).builtInSorted,
      isFalse,
    );
  });

  group('the built-in methods in settings an older version saved', () {
    test('say so by the places in the ids', () {
      expect(synced(olderSave(fresh)).builtInSorted, isFalse);
      expect(
        synced(olderSave(dragged(fresh, 'Silver', 0))).builtInSorted,
        isFalse,
      );
      for (final (title, place) in [('C', 0), ('A', 1), ('B', 2)]) {
        expect(
          synced(olderSave(dragged(fresh, title, place))).builtInSorted,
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
      expect(synced(olderSave(fresh), flowline).builtInSorted, isFalse);
      expect(
        synced(olderSave(dragged(fresh, 'B', 0)), flowline).builtInSorted,
        isTrue,
      );
    });

    test('count as sorted when the places prove nothing', () {
      // Signed out, B gone and D new: D's place is before C's though nobody
      // moved it, just as if the user had moved C up.
      final flowline = [
        for (final label in ['D', 'C', 'A']) {'label': label, 'enabled': true},
      ];
      expect(synced(olderSave(fresh), flowline).builtInSorted, isTrue);
    });

    test('with ids without a place go by the flowline\'s order', () {
      final sorted = dragged(fresh, 'C', 0);
      expect(synced(olderSave(fresh, numbered: false)).builtInSorted, isFalse);
      expect(synced(olderSave(sorted, numbered: false)).builtInSorted, isTrue);
    });
  });

  group('the countries in settings an older version saved', () {
    final plans = defaultConnectionMethodGroup(
      sortedMethodsFlowline,
      text,
      null,
    );
    List<String>? sortedPlans(SettingsGroup before, {bool numbered = true}) =>
        synced(
          olderSave(before, numbered: numbered),
          sortedMethodsFlowline,
        ).sortedPlans;

    test('are the user\'s once dragged or switched', () {
      expect(sortedPlans(plans), isEmpty);
      expect(sortedPlans(dragged(plans, 'Gold US', 0)), ['g']);
      expect(sortedPlans(switched(plans, 'Gold NL')), ['g']);
      expect(
        sortedPlans(switched(dragged(plans, 'Silver SE', 0), 'Gold DE')),
        unorderedEquals(['g', 's']),
      );
      expect(sortedPlans(planDragged(plans, 's', 0)), isEmpty);
    });

    test('are not the user\'s because the plan got another one', () {
      const added = {
        'label': 'Gold FR',
        'enabled': true,
        'kind': 'premium',
        'planId': 'g',
        'planName': 'Gold',
        'country': 'FR',
      };
      final now = synced(olderSave(plans), [added, ...sortedMethodsFlowline]);
      expect(methodTitles(now).take(5).last, 'Gold FR');
      expect(now.sortedPlans, isEmpty);
    });

    test('with ids without a place go by the flowline\'s order', () {
      expect(sortedPlans(plans, numbered: false), isEmpty);
      expect(sortedPlans(dragged(plans, 'Gold US', 0), numbered: false), ['g']);
    });

    test('stay noted for the next sync, though dragged back by then', () {
      final once = synced(
        olderSave(dragged(plans, 'Gold US', 0)),
        sortedMethodsFlowline,
      );
      final back = dragged(once, 'Gold US', 2);
      expect(synced(back, sortedMethodsFlowline).sortedPlans, ['g']);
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
