import 'package:defyx_vpn/features/insights/application/data_use_recorder.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// When the app asks the core how much data went through: as it starts, every
// five minutes while connected, as it leaves the screen and comes back, and
// when the connection ends. Never where Insights keeps no history.
class _Port implements DataUsePort {
  int asked = 0;

  /// Each answer has 10 bytes more than the one before.
  @override
  Future<List<DataUse>> getDataUse() async => [
    DataUse(since: 1, appsDown: 10 * ++asked),
  ];

  @override
  Future<DataUse?> getLiveDataUse() async => null;
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() => const ConnectionState();

  void become(ConnectionStatus status) =>
      state = ConnectionState(status: status);
}

class _App extends ConsumerStatefulWidget {
  const _App();

  @override
  ConsumerState<_App> createState() => _AppState();
}

class _AppState extends ConsumerState<_App> {
  @override
  void initState() {
    super.initState();
    DataUseRecorder.attach(ref);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  late _Port port;
  late _Connection connection;

  Future<ProviderContainer> start(
    WidgetTester tester, {
    bool history = true,
  }) async {
    SharedPreferences.setMockInitialValues({});
    port = _Port();
    connection = _Connection();
    final container = ProviderContainer(
      overrides: [
        dataUsePortProvider.overrideWithValue(port),
        insightsHistoryEnabledProvider.overrideWithValue(history),
        connectionStateProvider.overrideWith(() => connection),
      ],
    );
    addTearDown(container.dispose);
    container.read(connectionStateProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _App()),
    );
    await tester.pump();
    return container;
  }

  testWidgets('at the start, while connected and at the end', (tester) async {
    final container = await start(tester);
    expect(port.asked, 1);

    connection.become(ConnectionStatus.connected);
    await tester.pump();
    await tester.pump(const Duration(minutes: 4));
    expect(port.asked, 1);
    await tester.pump(const Duration(minutes: 1));
    expect(port.asked, 2);
    await tester.pump(const Duration(minutes: 5));
    expect(port.asked, 3);

    connection.become(ConnectionStatus.disconnected);
    await tester.pump();
    expect(port.asked, 4);
    await tester.pump(const Duration(hours: 1));
    expect(port.asked, 4);

    final history = await container.read(usageHistoryStoreProvider).load();
    expect(history.days.single.appsBytes, 40);
  });

  testWidgets('as the app leaves the screen and comes back', (tester) async {
    await start(tester);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(port.asked, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(port.asked, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(port.asked, 3);
  });

  testWidgets('never without a history, as on a TV', (tester) async {
    await start(tester, history: false);
    connection.become(ConnectionStatus.connected);
    await tester.pump(const Duration(minutes: 10));
    connection.become(ConnectionStatus.disconnected);
    await tester.pump();
    expect(port.asked, 0);
  });
}
