// What connects best goes first in the lists the user never sorted.
import 'package:defyx_vpn/features/connection_methods/domain/best_first.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sorted_methods.dart';

const _gold = ['Gold DE', 'Gold NL', 'Gold US', 'Gold sos'];
const _silver = ['Silver FI', 'Silver SE'];
const _builtIn = ['A', 'B', 'C'];

void main() {
  final now = DateTime(2026, 12, 26);
  final text = SettingsText();
  final fresh = defaultConnectionMethodGroup(sortedMethodsFlowline, text, null);

  /// The titles once [group] is sorted by [best]; null when nothing moves.
  List<String>? sorted(SettingsGroup group, List<String> best) {
    final result = withBestFirst(group.copyWith(bestMethods: best), now);
    return result == null ? null : methodTitles(result);
  }

  test('a country goes first in its plan, a method among the built-in', () {
    expect(methodTitles(fresh), [..._gold, ..._silver, ..._builtIn]);
    expect(sorted(fresh, ['B', 'Silver SE', 'Gold US', 'Gold NL', 'A']), [
      ...['Gold US', 'Gold DE', 'Gold NL', 'Gold sos'],
      ...['Silver SE', 'Silver FI'],
      ...['B', 'A', 'C'],
    ]);
  });

  test('sorted again, the one that was best before comes second', () {
    final first = withBestFirst(
      fresh.copyWith(bestMethods: ['Gold NL', 'Gold DE']),
      now,
    )!;
    expect(sorted(first, ['Gold US', 'Gold NL'])!.take(4), [
      ...['Gold US', 'Gold NL', 'Gold DE', 'Gold sos'],
    ]);
  });

  group('nothing moves', () {
    for (final (why, best) in [
      ('while nothing is known', <String>[]),
      ('when the best is on top', ['Gold DE', 'Gold US', 'Silver FI', 'A']),
      ('for a method that is gone', ['Bronze', 'Gold']),
      ('for a method that is off', ['C']),
      ('for a plan\'s SOS backup', ['Gold sos', 'Gold US']),
    ]) {
      test(why, () => expect(sorted(fresh, best), isNull));
    }

    test('in a plan that is off', () {
      final off = withPlanToggled(fresh, 'g', now)!;
      expect(sorted(off, ['Gold US']), isNull);
    });

    test('for an expired country', () {
      final expired = fresh.copyWith(
        items: [
          for (final item in fresh.items)
            item.title == 'Gold US'
                ? item.copyWith(expireAt: '2026-12-25T00:00:00Z')
                : item,
        ],
      );
      expect(sorted(expired, ['Gold US']), isNull);
    });
  });

  group('the user\'s own list stays', () {
    const best = ['Gold US', 'Silver SE', 'B'];

    test('after dragging a country, a method, or switching a country', () {
      expect(sorted(dragged(fresh, 'Gold NL', 0), best), [
        ...['Gold NL', 'Gold DE', 'Gold US', 'Gold sos'],
        ...['Silver SE', 'Silver FI', 'B', 'A', 'C'],
      ]);
      expect(sorted(dragged(fresh, 'C', 0), best), [
        ...['Gold US', 'Gold DE', 'Gold NL', 'Gold sos'],
        ...['Silver SE', 'Silver FI', 'C', 'A', 'B'],
      ]);
      expect(sorted(switched(fresh, 'Silver FI'), best), [
        ...['Gold US', 'Gold DE', 'Gold NL', 'Gold sos'],
        ...[..._silver, 'B', 'A', 'C'],
      ]);
    });

    test('also with what they switched back on or dragged back', () {
      final back = switched(switched(fresh, 'Gold DE'), 'Gold DE');
      expect(sorted(back, best)!.take(4), _gold);
      final there = dragged(dragged(fresh, 'Gold NL', 0), 'Gold NL', 1);
      expect(sorted(there, best)!.take(4), _gold);
    });

    test('but not after moving or switching the whole plan, or switching a '
        'built-in method', () {
      final moved = planDragged(fresh, 's', 0);
      expect(sorted(moved, best)!.take(3), [
        ...['Silver SE', 'Silver FI', 'Gold US'],
      ]);
      final onAgain = withPlanToggled(withPlanToggled(fresh, 'g')!, 'g')!;
      expect(sorted(onAgain, best)!.first, 'Gold US');
      expect(sorted(switched(fresh, 'C'), ['C'])!.skip(6), ['C', 'A', 'B']);
    });
  });

  test('a list is sorted while its best is on top, until the user\'s', () {
    bool isSorted(SettingsGroup group) => BestFirst.isSorted(
      group,
      BestFirst.lists(splitNavigation(group.items).methods).first,
      now,
    );
    expect(isSorted(fresh), isFalse);
    final notYet = fresh.copyWith(bestMethods: ['Gold US', 'Gold DE']);
    expect(isSorted(notYet), isFalse);
    final done = withBestFirst(notYet, now)!;
    expect(isSorted(done), isTrue);
    expect(isSorted(switched(done, 'Gold NL')), isFalse);
  });

  test('reset puts the best first at once, and sorts by it again', () {
    final users = switched(
      dragged(dragged(fresh, 'C', 0), 'Gold NL', 0),
      'Silver FI',
    ).copyWith(bestMethods: ['Gold US', 'B']);
    final reset = defaultConnectionMethodGroup(
      sortedMethodsFlowline,
      text,
      users,
    );
    expect(methodTitles(reset), [
      ...['Gold US', 'Gold DE', 'Gold NL', 'Gold sos'],
      ...[..._silver, 'B', 'A', 'C'],
    ]);
    expect(sorted(reset, ['Silver SE', 'A'])!.skip(4), [
      ...['Silver SE', 'Silver FI', 'A', 'B', 'C'],
    ]);
  });

  test('it is saved, and kept in step with the flowline', () {
    final users = switched(
      fresh,
      'Gold DE',
    ).copyWith(bestMethods: ['Gold US', 'Silver SE', 'A']);
    final loaded = SettingsGroup.fromJson(users.toJson());
    final synced = syncedConnectionMethodGroup(
      loaded,
      sortedMethodsFlowline,
      text,
    );
    expect(synced.sortedPlans, ['g']);
    expect(synced.bestMethods, ['Gold US', 'Silver SE', 'A']);
    // A sync comes during a connection too, so it moves nothing itself.
    expect(methodTitles(synced), methodTitles(users));

    // Signed out, nothing names the plans any more.
    final signedOut = syncedConnectionMethodGroup(loaded, [
      for (final title in _builtIn) {'label': title, 'enabled': true},
    ], text);
    expect(signedOut.sortedPlans, isEmpty);
    expect(signedOut.bestMethods, ['A']);
  });

  test('other groups save nothing about it', () {
    final other = SettingsGroup(
      id: 'other',
      title: 'O',
      items: MethodLayout.normalize(const []),
      isDraggable: false,
    );
    final saved = SettingsGroup.fromJson(other.toJson());
    for (final key in ['builtInSorted', 'sortedPlans', 'bestMethods']) {
      expect(saved.toJson(), isNot(contains(key)));
    }
  });
}
