import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/application/live_data_provider.dart';
import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/live_data_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/premium_lock.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_card.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

// What goes through now: asked for every five seconds, only while the VPN is
// connected, the app is on the screen and the card shows.
class _Port implements DataUsePort {
  int asked = 0;
  DataUse? now = const DataUse(since: 1, appsDown: 5000, appsUp: 700);

  void carry({int down = 0, int up = 0}) => now = DataUse(
    since: now!.since,
    appsDown: now!.appsDown + down,
    appsUp: now!.appsUp + up,
  );

  @override
  Future<DataUse?> getLiveDataUse() async {
    asked++;
    return now;
  }

  @override
  Future<List<DataUse>> getDataUse() async => const [];
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);

  void become(ConnectionStatus status) =>
      state = ConnectionState(status: status);
}

void main() {
  late _Port port;
  late _Connection connection;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester) async {
    port = _Port();
    connection = _Connection();
    container = ProviderContainer(
      overrides: [
        dataUsePortProvider.overrideWithValue(port),
        connectionStateProvider.overrideWith(() => connection),
      ],
    );
    addTearDown(container.dispose);
    container.listen(liveDataProvider, (_, _) {});
    await tester.pump();
  }

  List<(int, int)> steps() => [
    for (final s in container.read(liveDataProvider).steps) (s.up, s.down),
  ];

  testWidgets('each step has what came since the one before', (tester) async {
    await start(tester);
    // What went through before isn't of now.
    expect(steps(), isEmpty);
    port.carry(down: 300, up: 20);
    await tester.pump(LiveData.step);
    await tester.pump(LiveData.step);
    expect(steps(), [(20, 300), (0, 0)]);

    for (var i = 0; i < 20; i++) {
      port.carry(down: 1);
      await tester.pump(LiveData.step);
    }
    expect(steps(), List.filled(LiveData.stepCount, (0, 1)));
    container.dispose();
  });

  testWidgets('a core that began anew, or says nothing, adds no step', (
    tester,
  ) async {
    await start(tester);
    port.now = const DataUse(since: 2, appsDown: 9000);
    await tester.pump(LiveData.step);
    expect(steps(), isEmpty);
    port.now = null;
    await tester.pump(LiveData.step);
    expect(steps(), isEmpty);
    container.dispose();
  });

  testWidgets('asks nothing while it isn\'t connected', (tester) async {
    await start(tester);
    port.carry(down: 300);
    await tester.pump(LiveData.step);
    connection.become(ConnectionStatus.disconnected);
    await tester.pump();
    final asked = port.asked;
    await tester.pump(const Duration(minutes: 1));
    expect(port.asked, asked);
    expect(steps(), isEmpty);
    container.dispose();
  });

  testWidgets(
    'away from the screen it rests, and counts nothing of that time',
    (tester) async {
      await start(tester);
      final binding = tester.binding;
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      for (final state in [
        AppLifecycleState.resumed,
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      final asked = port.asked;
      port.carry(down: 1000000);
      await tester.pump(const Duration(minutes: 1));
      expect(port.asked, asked);

      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      port.carry(down: 7);
      await tester.pump(LiveData.step);
      expect(steps(), [(0, 7)]);
      container.dispose();
    },
  );

  final card = find.byType(LiveDataCard);
  final lock = find.descendant(of: card, matching: find.byType(PremiumLock));
  Finder text(String text) =>
      find.descendant(of: card, matching: find.text(text));

  Future<void> show(WidgetTester tester, {bool? premium = true}) =>
      pumpInsights(
        tester,
        status: ConnectionStatus.connected,
        summary: InsightsSummary.from(const InsightsHistory(), DateTime.now()),
        size: const Size(393, 1400),
        live: sampleLive,
        premium: premium,
      );

  for (final premium in [true, null]) {
    testWidgets('the card says how much it was (Premium: $premium)', (
      tester,
    ) async {
      await show(tester, premium: premium);
      expect(lock, findsNothing);
      expect(text('1.2 MB'), findsOneWidget);
      expect(text('5.7 MB'), findsOneWidget);
      expect(find.bySemanticsLabel('upload: 1.2 MB'), findsOneWidget);

      await tester.tap(text('LIVE DATA USAGE'));
      await tester.pumpAndSettle();
      expect(find.textContaining('in the last 25 seconds'), findsOneWidget);
    });
  }

  testWidgets('without Premium: a lock, which opens the Premium page', (
    tester,
  ) async {
    await show(tester, premium: false);
    // Nothing asks the core behind the lock.
    final providers = ProviderScope.containerOf(tester.element(card));
    expect(providers.exists(liveDataProvider), isFalse);
    expect(lock, findsOneWidget);
    expect(text('1.2 MB'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('upload: ')), findsNothing);
    expect(
      find.bySemanticsLabel('Live data usage: Premium only'),
      findsOneWidget,
    );
    expect(tester.getSize(card), tester.getSize(find.byType(WeeklyUsageCard)));

    await tester.tap(lock);
    await tester.pumpAndSettle();
    expect(find.text('premium page'), findsOneWidget);
  });
}
