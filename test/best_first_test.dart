// What connects best goes first among the built-in methods, while their user
// never sorted them.
import 'package:defyx_vpn/features/connection_methods/domain/apps_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sorted_methods.dart';

const _plans = [
  ...['Gold DE', 'Gold NL', 'Gold US', 'Gold sos'],
  ...['Silver FI', 'Silver SE'],
];

void main() {
  final now = DateTime(2026, 12, 26);
  final text = SettingsText();
  final fresh = defaultConnectionMethodGroup(sortedMethodsFlowline, text, null);

  /// The built-in methods once [group] is sorted by [best]; null when
  /// nothing moves.
  List<String>? sorted(SettingsGroup group, List<String> best) {
    final result = withAppsOrder(group.copyWith(bestMethods: best), now);
    return result == null
        ? null
        : methodTitles(result).skip(_plans.length).toList();
  }

  test('the best goes to the top, and no plan or country moves', () {
    expect(methodTitles(fresh), [..._plans, 'A', 'B', 'C']);
    final result = withAppsOrder(
      fresh.copyWith(bestMethods: ['Silver SE', 'B', 'Gold US', 'A']),
      now,
    )!;
    expect(methodTitles(result), [..._plans, 'B', 'A', 'C']);
  });

  test('sorted again, the one that was best before comes second', () {
    final first = withAppsOrder(fresh.copyWith(bestMethods: ['B']), now)!;
    expect(sorted(first, ['A', 'B']), ['A', 'B', 'C']);
  });

  group('nothing moves', () {
    for (final (why, best) in [
      ('while nothing is known', <String>[]),
      ('when the best is on top', ['A', 'B']),
      ('for a method that is gone', ['Bronze', 'Gold']),
      ('for a method that is off', ['C']),
      ('for a country', ['Gold US']),
    ]) {
      test(why, () => expect(sorted(fresh, best), isNull));
    }
  });

  test('the user\'s own list stays', () {
    expect(sorted(dragged(fresh, 'C', 0), ['B']), isNull);
    final there = dragged(dragged(fresh, 'C', 0), 'C', 2);
    expect(sorted(there, ['B']), isNull);
  });

  test('but switching a method, or sorting the countries, makes it no '
      'list of theirs', () {
    expect(sorted(switched(fresh, 'C'), ['C']), ['C', 'A', 'B']);
    expect(sorted(dragged(fresh, 'Gold US', 0), ['B']), ['B', 'A', 'C']);
  });

  test('the list is sorted while its best is on top, until the user\'s', () {
    bool isSorted(SettingsGroup group) => AppsOrder.isSorted(
      group,
      AppsOrder.lists(splitNavigation(group.items).methods).last,
      now,
    );
    expect(isSorted(fresh), isFalse);
    final notYet = fresh.copyWith(bestMethods: ['B', 'A']);
    expect(isSorted(notYet), isFalse);
    final done = withAppsOrder(notYet, now)!;
    expect(isSorted(done), isTrue);
    expect(isSorted(dragged(done, 'C', 0)), isFalse);
  });

  test('one method is no list to sort, nor is a plan without countries', () {
    final alone = defaultConnectionMethodGroup(
      const [
        {'label': 'Bronze', 'enabled': true, 'kind': 'premium'},
        {'label': 'A', 'enabled': true},
      ],
      text,
      null,
    ).copyWith(bestMethods: ['Bronze', 'A']);
    final lists = AppsOrder.lists(splitNavigation(alone.items).methods);
    expect(lists.single.single.title, 'A');
    expect(AppsOrder.isSorted(alone, lists.single, now), isFalse);
  });

  test('reset puts the best first at once, and sorts by it again', () {
    final users = dragged(fresh, 'C', 0).copyWith(bestMethods: ['B']);
    final reset = defaultConnectionMethodGroup(
      sortedMethodsFlowline,
      text,
      users,
    );
    expect(methodTitles(reset), [..._plans, 'B', 'A', 'C']);
    expect(sorted(reset, ['A']), ['A', 'B', 'C']);
  });

  test('it is saved, and kept in step with the flowline', () {
    final loaded = SettingsGroup.fromJson(
      fresh.copyWith(bestMethods: ['Gold US', 'Silver SE', 'B']).toJson(),
    );
    final synced = syncedConnectionMethodGroup(
      loaded,
      sortedMethodsFlowline,
      text,
    );
    expect(synced.bestMethods, ['Gold US', 'Silver SE', 'B']);
    // A sync comes during a connection too, so it moves nothing itself.
    expect(methodTitles(synced), methodTitles(fresh));

    // Signed out, nothing names the plans any more.
    final signedOut = syncedConnectionMethodGroup(loaded, [
      for (final title in ['A', 'B', 'C']) {'label': title, 'enabled': true},
    ], text);
    expect(signedOut.bestMethods, ['B']);
  });

  test('other groups save nothing about the order', () {
    final other = SettingsGroup(
      id: 'other',
      title: 'O',
      items: MethodLayout.normalize(const []),
      isDraggable: false,
    );
    final saved = SettingsGroup.fromJson(other.toJson()).toJson();
    for (final key in [
      ...['builtInSorted', 'sortedPlans', 'bestMethods'],
      ...['fastest', 'failedAt'],
    ]) {
      expect(saved, isNot(contains(key)));
    }
  });
}
