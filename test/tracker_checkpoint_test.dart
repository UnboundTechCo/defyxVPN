import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

// Saving a connection while it runs, so a killed app loses little time and
// a restart doesn't count the saved part twice.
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

  test('checkpoints save the time so far, counted once', () {
    feed(ConnectionStatus.connected, 0);
    expect(tracker.checkpoint(at(0)), isNull);
    apply(tracker.checkpoint(at(300)));
    expect(summary().protectedTotal, const Duration(minutes: 5));
    expect(tracker.countedUntil, at(300));
    apply(tracker.checkpoint(at(600)));
    feed(ConnectionStatus.disconnected, 660);
    expect(summary().protectedTotal, const Duration(minutes: 11));
    expect(tracker.countedUntil, isNull);
    expect(tracker.checkpoint(at(900)), isNull);
  });

  test('a restart still connected counts on from what was saved', () {
    // The earlier run saved up to 10 minutes into a session from t0.
    tracker.resumeAfter = at(600);
    feed(ConnectionStatus.connected, 0);
    feed(ConnectionStatus.disconnected, 900);
    expect(summary().protectedTotal, const Duration(minutes: 5));
    // A later session starts after the saved time: counted in full.
    tracker.resumeAfter = at(600);
    feed(ConnectionStatus.connected, 1000);
    feed(ConnectionStatus.disconnected, 1060);
    expect(summary().protectedTotal, const Duration(minutes: 6));
  });
}
