import 'package:defyx_vpn/features/insights/application/usage_session_tracker.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t0 = DateTime(2026, 12, 18, 10);

  test('a session runs from connected until the VPN leaves it', () {
    final tracker = UsageSessionTracker()..noteProtocol('xray');
    expect(
      tracker.onState(
        const ConnectionState(status: ConnectionStatus.loading),
        t0,
      ),
      isNull,
    );
    tracker.onState(
      ConnectionState(status: ConnectionStatus.connected, connectedAt: t0),
      t0,
    );
    tracker.noteLocation('DE');
    final ended = tracker.onState(
      const ConnectionState(status: ConnectionStatus.disconnecting),
      t0.add(const Duration(minutes: 30)),
    )!;
    expect(ended.start, t0);
    expect(ended.duration, const Duration(minutes: 30));
    expect(ended.protocol, 'XRAY');
    expect(ended.location, 'de');
    expect(tracker.isTracking, isFalse);
    expect(
      tracker.onState(
        const ConnectionState(),
        t0.add(const Duration(hours: 1)),
      ),
      isNull,
    );
  });

  test('every check holds while connected, none otherwise', () {
    expect(
      ConnectionStatus.connected.passedChecks,
      SecurityCheck.values.toSet(),
    );
    expect(ConnectionStatus.connected.isSecure, isTrue);
    expect(ConnectionStatus.error.passedChecks, isEmpty);
    expect(ConnectionStatus.disconnected.isSecure, isFalse);
  });

  test('the store keeps recent sessions and drops old ones', () async {
    SharedPreferences.setMockInitialValues({});
    final store = UsageHistoryStore(now: () => t0);
    await store.add(
      UsageSession(
        start: t0.subtract(const Duration(days: 30)),
        duration: const Duration(hours: 1),
        protocol: 'WARP',
        location: 'us',
      ),
    );
    await store.add(
      UsageSession(
        start: t0,
        duration: const Duration(hours: 2),
        protocol: 'XRAY',
        location: 'de',
      ),
    );
    final sessions = await store.load();
    expect(sessions, hasLength(1));
    expect(sessions.single.protocol, 'XRAY');
  });

  test('an unreadable store reads as empty', () async {
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{oops'});
    expect(await UsageHistoryStore().load(), isEmpty);
  });
}
