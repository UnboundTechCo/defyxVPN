import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t0 = DateTime(2026, 12, 18, 10);
  var history = const InsightsHistory();
  late ConnectionTracker tracker;

  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

  void apply(HistoryChange? change) {
    if (change != null) history = change(history);
  }

  void feed(ConnectionStatus status, int seconds) => apply(
    tracker.onState(
      ConnectionState(
        status: status,
        connectedAt: status == ConnectionStatus.connected ? at(seconds) : null,
      ),
      at(seconds),
    ),
  );

  InsightsSummary summary() => InsightsSummary.from(history, t0);

  setUp(() {
    history = const InsightsHistory();
    tracker = ConnectionTracker();
  });

  test('protected time from connected until it stops, with its method', () {
    apply(tracker.noteMethod('xray', at(0)));
    feed(ConnectionStatus.loading, 0);
    feed(ConnectionStatus.connected, 6);
    apply(tracker.noteExit('DE', at(9)));
    feed(ConnectionStatus.disconnecting, 606);
    feed(ConnectionStatus.disconnected, 607);
    expect(summary().protectedTotal, const Duration(minutes: 10));
    // The exit arrived after connecting; it counts for the whole session.
    expect(summary().protocols, [
      (name: 'XRAY', time: const Duration(minutes: 10)),
    ]);
    expect(summary().locations, [
      (name: 'de', time: const Duration(minutes: 10)),
    ]);
  });

  test('a new exit or method while connected starts a new segment', () {
    apply(tracker.noteMethod('WARP', at(0)));
    feed(ConnectionStatus.connected, 0);
    apply(tracker.noteExit('nl', at(1)));
    apply(tracker.noteExit('NL', at(60)));
    apply(tracker.noteExit('de', at(120)));
    apply(tracker.noteMethod('xray', at(300)));
    feed(ConnectionStatus.noInternet, 600);
    final s = summary();
    expect(s.protectedTotal, const Duration(minutes: 10));
    expect(s.locations, [
      (name: 'de', time: const Duration(minutes: 8)),
      (name: 'nl', time: const Duration(minutes: 2)),
    ]);
    expect(s.protocols, [
      (name: 'XRAY', time: const Duration(minutes: 5)),
      (name: 'WARP', time: const Duration(minutes: 5)),
    ]);
  });

  test('no time without a connection; unknown exits are left out', () {
    apply(tracker.noteExit('de', at(0)));
    feed(ConnectionStatus.loading, 0);
    feed(ConnectionStatus.error, 5);
    expect(history.days, isEmpty);
    feed(ConnectionStatus.connected, 10);
    apply(tracker.noteExit('xx', at(11)));
    apply(tracker.noteExit('', at(12)));
    feed(ConnectionStatus.disconnected, 70);
    expect(summary().protectedTotal, const Duration(minutes: 1));
    expect(summary().locations, isEmpty);
  });

  test('each connection reports its own exit country', () {
    feed(ConnectionStatus.connected, 0);
    apply(tracker.noteExit('de', at(1)));
    feed(ConnectionStatus.disconnected, 60);
    feed(ConnectionStatus.connected, 100);
    feed(ConnectionStatus.disconnected, 160);
    expect(summary().locations, [
      (name: 'de', time: const Duration(minutes: 1)),
    ]);
    expect(summary().protectedTotal, const Duration(minutes: 2));
  });

  test('the store prunes, and clear removes everything', () async {
    SharedPreferences.setMockInitialValues({});
    final store = UsageHistoryStore(now: () => t0);
    await store.update(
      (h) => h
          .addProtected(DateTime(2026, 11, 1, 9), DateTime(2026, 11, 1, 10))
          .addProtected(t0, t0.add(const Duration(hours: 1))),
    );
    expect((await store.load()).days, hasLength(1));
    await store.clear();
    expect((await store.load()).days, isEmpty);
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{oops'});
    expect((await UsageHistoryStore().load()).days, isEmpty);
  });
}
