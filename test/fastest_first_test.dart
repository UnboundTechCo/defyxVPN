// A plan's countries: the fastest first, as the flowline has them, while
// their user never sorted them.
import 'package:defyx_vpn/features/connection_methods/domain/apps_order.dart';
import 'package:defyx_vpn/features/connection_methods/domain/fastest_first.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sorted_methods.dart';

const _asBefore = ['Gold DE', 'Gold NL', 'Gold US', 'Gold sos'];
const _asNow = ['Gold US', 'Gold DE', 'Gold NL', 'Gold sos'];
const _silver = ['Silver FI', 'Silver SE'];
const _builtIn = ['A', 'B', 'C'];

void main() {
  final now = DateTime(2026, 12, 27);
  final text = SettingsText();

  /// The flowline once the backend found the US the fastest.
  final faster = flowlineWithGold(_asNow);
  final fresh = defaultConnectionMethodGroup(sortedMethodsFlowline, text, null);
  SettingsGroup synced(SettingsGroup saved) =>
      syncedConnectionMethodGroup(saved, faster, text);

  /// The titles once [group] is sorted at [at]; null when nothing moves.
  List<String>? sorted(SettingsGroup group, [DateTime? at]) {
    final result = withAppsOrder(group, at ?? now);
    return result == null ? null : methodTitles(result);
  }

  test('they follow the flowline, at the next sort', () {
    final known = synced(fresh);
    // A sync comes during a connection too, so it moves nothing itself.
    expect(methodTitles(known), [..._asBefore, ..._silver, ..._builtIn]);
    expect(sorted(known), [..._asNow, ..._silver, ..._builtIn]);
    expect(sorted(withAppsOrder(known, now)!), isNull);
  });

  test('a plan\'s SOS backup keeps its place', () {
    const sosFirst = ['Gold sos', 'Gold DE', 'Gold NL', 'Gold US'];
    final saved = defaultConnectionMethodGroup(
      flowlineWithGold(sosFirst),
      text,
      null,
    );
    expect(sorted(synced(saved))!.take(4), [
      ...['Gold sos', 'Gold US', 'Gold DE', 'Gold NL'],
    ]);
  });

  test('what connects best says nothing of how fast it is', () {
    final known = synced(fresh).copyWith(bestMethods: ['Gold NL', 'Gold DE']);
    expect(sorted(known)!.take(4), _asNow);
  });

  group('the user\'s own list stays', () {
    test('after dragging a country, or switching one', () {
      for (final users in [
        dragged(fresh, 'Gold NL', 0),
        dragged(dragged(fresh, 'Gold NL', 0), 'Gold NL', 1),
        switched(fresh, 'Gold NL'),
      ]) {
        expect(sorted(synced(users)), isNull);
      }
    });

    test('but not after moving or switching the whole plan', () {
      final moved = planDragged(fresh, 's', 0);
      expect(sorted(synced(moved)), [..._silver, ..._asNow, ..._builtIn]);
      final onAgain = withPlanToggled(withPlanToggled(fresh, 'g')!, 'g')!;
      expect(sorted(synced(onAgain))!.take(4), _asNow);
    });
  });

  test('reset sorts by speed, whatever the user or a failure did', () {
    final users = FastestFirst.withFailure(
      synced(dragged(fresh, 'Gold NL', 0)),
      'Gold US',
    )!;
    final reset = defaultConnectionMethodGroup(faster, text, users);
    expect(methodTitles(reset), [..._asNow, ..._silver, ..._builtIn]);
    expect(reset.failedAt, isEmpty);
    // And it goes on so: the list is the app's again.
    final back = syncedConnectionMethodGroup(
      reset,
      sortedMethodsFlowline,
      text,
    );
    expect(sorted(back)!.take(4), _asBefore);
  });

  group('one that failed', () {
    final failed = FastestFirst.withFailure(fresh, 'Gold DE', now)!;
    const behind = ['Gold NL', 'Gold US', 'Gold DE', 'Gold sos'];

    test('goes after the others for three days', () {
      expect(sorted(failed)!.take(4), behind);
      final later = withAppsOrder(failed, now)!;
      final over = now.add(const Duration(days: 3));
      const minute = Duration(minutes: 1);
      expect(sorted(later, over.subtract(minute)), isNull);
      final tryAgain = sorted(later, over)!;
      expect(tryAgain.take(4), _asBefore);
    });

    test('unless it is known to connect well here', () {
      expect(sorted(failed.copyWith(bestMethods: ['Gold DE'])), isNull);
    });

    test('keeps its place among others that failed', () {
      final two = FastestFirst.withFailure(failed, 'Gold NL', now)!;
      expect(sorted(two)!.take(3), ['Gold US', 'Gold DE', 'Gold NL']);
      final all = FastestFirst.withFailure(two, 'Gold US', now)!;
      expect(sorted(all), isNull);
    });

    test('is noted once, and only for a country', () {
      SettingsGroup? again(String title, Duration later) =>
          FastestFirst.withFailure(failed, title, now.add(later));
      expect(again('Gold DE', const Duration(hours: 5)), isNull);
      expect(again('Gold DE', const Duration(days: 4)), isNotNull);
      for (final other in ['A', 'Gold sos', 'Gone', '']) {
        expect(again(other, Duration.zero), isNull);
      }
    });

    test('is saved, and forgotten once the flowline drops it', () {
      final loaded = SettingsGroup.fromJson(failed.toJson());
      expect(loaded.failedAt, {'Gold DE': now});
      expect(synced(loaded).failedAt, {'Gold DE': now});
      final without = flowlineWithGold(['Gold NL', 'Gold US']);
      final gone = syncedConnectionMethodGroup(loaded, without, text);
      expect(gone.failedAt, isEmpty);
    });

    test('is left out when the saved date can\'t be read', () {
      final json = failed.toJson();
      SettingsGroup loaded(Object? failedAt) =>
          SettingsGroup.fromJson({...json, 'failedAt': failedAt});
      final dates = {'Gold DE': 'lately', 'Gold NL': now.toIso8601String()};
      expect(loaded(dates).failedAt, {'Gold NL': now});
      expect(loaded('lately').failedAt, isEmpty);
    });
  });

  test('the flowline\'s order is saved, for a start without a sync', () {
    final loaded = SettingsGroup.fromJson(synced(fresh).toJson());
    expect(sorted(loaded), [..._asNow, ..._silver, ..._builtIn]);
  });

  test('a country the flowline has no place for leaves its list alone', () {
    final some = fresh.copyWith(fastest: ['Gold US', 'Gold DE', ..._silver]);
    expect(sorted(some), isNull);
  });

  test('the list is sorted while it has that order, until the user\'s', () {
    bool isSorted(SettingsGroup group) => AppsOrder.isSorted(
      group,
      AppsOrder.lists(splitNavigation(group.items).methods).first,
      now,
    );
    expect(isSorted(fresh), isTrue);
    expect(isSorted(synced(fresh)), isFalse);
    expect(isSorted(withAppsOrder(synced(fresh), now)!), isTrue);
    expect(isSorted(switched(fresh, 'Gold NL')), isFalse);
    // Saved by a version that kept no such order: not until it is synced.
    expect(isSorted(fresh.copyWith(fastest: [])), isFalse);
    expect(isSorted(olderSave(fresh)), isFalse);
  });

  test('a single country and its SOS backup are no list to sort', () {
    final one = defaultConnectionMethodGroup(
      flowlineWithGold(['Gold sos', 'Gold DE']),
      text,
      null,
    );
    final rows = AppsOrder.lists(splitNavigation(one.items).methods).first;
    expect(rows, hasLength(2));
    expect(AppsOrder.of(one, rows, now), isNull);
  });
}
