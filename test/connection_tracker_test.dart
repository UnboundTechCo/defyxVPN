import 'package:defyx_vpn/features/insights/application/connection_tracker.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/home_region.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t0 = DateTime(2026, 12, 18, 10);
  var history = const InsightsHistory();

  void feed(ConnectionTracker tracker, ConnectionStatus status, int seconds) {
    final at = t0.add(Duration(seconds: seconds));
    final change = tracker.onState(
      ConnectionState(
        status: status,
        connectedAt: status == ConnectionStatus.connected ? at : null,
      ),
      at,
    );
    if (change != null) history = change(history);
  }

  setUp(() => history = const InsightsHistory());

  test('an attempt that connects, then protected time until it stops', () {
    final tracker = ConnectionTracker()..noteMethod('xray');
    feed(tracker, ConnectionStatus.loading, 0);
    feed(tracker, ConnectionStatus.analyzing, 2);
    feed(tracker, ConnectionStatus.connected, 6);
    feed(tracker, ConnectionStatus.disconnecting, 606);
    feed(tracker, ConnectionStatus.disconnected, 607);
    final summary = InsightsSummary.from(history, t0);
    expect(summary.attempts, 1);
    expect(summary.successes, 1);
    expect(summary.typicalConnectTime, const Duration(seconds: 6));
    expect(summary.methods.single.name, 'XRAY');
    expect(summary.protectedTotal, const Duration(minutes: 10));
  });

  test('a failure counts; a cancel and lost internet do not', () {
    final tracker = ConnectionTracker()..noteMethod('WARP');
    feed(tracker, ConnectionStatus.loading, 0);
    feed(tracker, ConnectionStatus.error, 5);
    feed(tracker, ConnectionStatus.loading, 10);
    feed(tracker, ConnectionStatus.disconnected, 12);
    feed(tracker, ConnectionStatus.loading, 20);
    feed(tracker, ConnectionStatus.noInternet, 21);
    final summary = InsightsSummary.from(history, t0);
    expect(summary.attempts, 1);
    expect(summary.successes, 0);
    expect(summary.methods.single, (name: 'WARP', attempts: 1, successes: 0));
  });

  test('checks pass only on what was measured', () {
    const off = SecurityInputs(status: ConnectionStatus.disconnected);
    expect(off.passed, isEmpty);
    const justUp = SecurityInputs(status: ConnectionStatus.connected);
    expect(justUp.passed, {SecurityCheck.connectedToVpn});
    const abroad = SecurityInputs(
      status: ConnectionStatus.connected,
      pingMs: 85,
      exitCountry: 'DE',
      homeCountry: 'ir',
    );
    expect(abroad.passed, SecurityCheck.values.toSet());
    const sameCountry = SecurityInputs(
      status: ConnectionStatus.connected,
      pingMs: 85,
      exitCountry: 'ir',
      homeCountry: 'ir',
    );
    expect(sameCountry.passed, isNot(contains(SecurityCheck.locationHidden)));
    const unknownExit = SecurityInputs(
      status: ConnectionStatus.connected,
      exitCountry: 'xx',
    );
    expect(unknownExit.knownExit, isNull);
  });

  test('time zones map to countries', () {
    expect(HomeRegion.ofTimeZone('Asia/Tehran'), 'ir');
    expect(HomeRegion.ofTimeZone('Mars/Olympus'), isNull);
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
