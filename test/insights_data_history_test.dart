import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The data in the Insights history: the core's sums only grow while it runs,
// so each count adds what is new since the last one.
void main() {
  var now = DateTime(2026, 12, 18, 10);
  late UsageHistoryStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 18, 10);
    store = UsageHistoryStore(now: () => now);
  });

  DataUse run(int since, int down, {int up = 0, int? own, DateTime? until}) =>
      DataUse(
        since: since,
        appsDown: down,
        appsUp: up,
        ownDown: own,
        until: until,
      );

  Future<UsedData> data([DateTime? at]) async =>
      InsightsSummary.from(await store.load(), at ?? now).data;

  test('a count adds only what is new since the last one', () async {
    await store.countData([run(1, 100, up: 20)]);
    await store.countData([run(1, 100, up: 20)]);
    await store.countData([run(1, 150, up: 30, own: 7)]);
    expect(await data(), (apps: 180, own: 7));
  });

  test('a new run of the core counts from zero', () async {
    await store.countData([run(1, 100, own: 5)]);
    await store.countData([run(2, 40)]);
    await store.countData([run(2, 60, own: 1)]);
    expect(await data(), (apps: 160, own: 6));
  });

  test('a run that ended without the app counts on the day it ended', () async {
    await store.countData([run(1, 100)]);
    final ended = now;
    now = DateTime(2026, 12, 20, 9);
    await store.countData([run(1, 130, until: ended), run(2, 0)]);
    final days = (await store.load()).days;
    expect([for (final d in days) (d.day, d.appsBytes)], [('2026-12-18', 130)]);
    // Told again, as the running one: nothing twice.
    await store.countData([run(1, 130, until: ended), run(2, 5)]);
    expect(await data(), (apps: 135, own: 0));
  });

  // On iPhone and Mac the tunnel keeps the sums and tells the time with each.
  test('a running one with a time counts on that day', () async {
    await store.countData([run(1, 100, until: now)]);
    now = DateTime(2026, 12, 19, 8);
    await store.countData([run(1, 160, until: now)]);
    await store.countData([run(1, 160, until: now), run(2, 5, until: now)]);
    final days = (await store.load()).days;
    expect(
      [for (final d in days) (d.day, d.appsBytes)],
      [('2026-12-18', 100), ('2026-12-19', 65)],
    );
  });

  // The VPN stayed on for days without the app: the system's side of it kept
  // the sums that each day ended with.
  test('what the apps sent and received stays apart', () async {
    await store.countData([run(1, 100, up: 20)]);
    await store.countData([run(1, 100, up: 50)]);
    final today = InsightsSummary.from(await store.load(), now).week.last;
    expect(today.day, DateTime(2026, 12, 18));
    expect(today.traffic, (up: 50, down: 100));
  });

  test('a run over midnight counts on each of its days', () async {
    await store.countData([run(1, 100, own: 1, until: now)]);
    final ends = [
      run(1, 130, own: 2, until: DateTime(2026, 12, 18, 23, 58)),
      run(1, 200, own: 2, until: DateTime(2026, 12, 19, 23, 58)),
    ];
    now = DateTime(2026, 12, 20, 9);
    await store.countData([...ends, run(1, 205, own: 4)]);
    // An earlier day told again changes nothing, then or later.
    await store.countData([run(1, 205, own: 4), ends.first]);
    await store.countData([run(1, 215, own: 4)]);
    final summary = InsightsSummary.from(await store.load(), now);
    expect(
      [for (final d in summary.week.skip(4)) d.traffic],
      [(up: 0, down: 130), (up: 0, down: 70), (up: 0, down: 15)],
    );
    expect(summary.data, (apps: 215, own: 4));
  });

  test('after 14 days the data goes with its day', () async {
    await store.countData([run(1, 100)]);
    now = DateTime(2026, 12, 31, 10);
    await store.countData([run(1, 101)]);
    expect(await data(), (apps: 101, own: 0));
    now = DateTime(2027, 1, 1, 10);
    expect(await data(), (apps: 1, own: 0));
  });

  test('what was deleted does not come back with the next count', () async {
    await store.countData([run(1, 100, own: 5)]);
    await store.clear();
    expect(await data(), (apps: 0, own: 0));
    await store.countData([run(1, 104, own: 5)]);
    expect(await data(), (apps: 4, own: 0));
  });

  test('time and data saved at the same moment both stay', () async {
    await Future.wait([
      store.update((h) => h.addProtected(now, now.add(_hour))),
      store.countData([run(1, 100)]),
      store.update((h) => h.addProtected(now, now.add(_hour))),
    ]);
    final day = (await store.load()).days.single;
    expect(day.protectedSeconds, 7200);
    expect(day.appsBytes, 100);
  });

  test('a save that fails does not hold up the next', () async {
    await expectLater(
      store.update((_) => throw StateError('no')),
      throwsStateError,
    );
    await store.countData([run(1, 3)]);
    expect(await data(), (apps: 3, own: 0));
  });

  test('a history from before the count is read as it is', () async {
    SharedPreferences.setMockInitialValues({
      UsageHistoryStore.key:
          '{"v":2,"days":[{"d":"2026-12-17","p":60,"m":{},"x":{}}]}',
    });
    expect(await data(), (apps: 0, own: 0));
    await store.countData([run(1, 9)]);
    final summary = InsightsSummary.from(await store.load(), now);
    expect(summary.protectedTotal, const Duration(minutes: 1));
    expect(summary.data, (apps: 9, own: 0));
  });
}

const _hour = Duration(hours: 1);
