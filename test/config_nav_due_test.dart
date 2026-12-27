// The config navigator waits a few seconds after a connect, so our own ad
// shows first; a connection found at start-up counts from when it was made.
import 'package:defyx_vpn/features/home/application/config_nav_due_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() => const ConnectionState();

  void show(ConnectionStatus status, {DateTime? since}) =>
      state = ConnectionState(status: status, connectedAt: since);
}

void main() {
  late _Connection connection;
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [connectionStateProvider.overrideWith(_Connection.new)],
    );
    addTearDown(container.dispose);
    container.listen(configNavDueProvider, (_, _) {});
    connection =
        container.read(connectionStateProvider.notifier) as _Connection;
  });

  bool due() => container.read(configNavDueProvider);
  void connect([Duration ago = Duration.zero]) => connection.show(
    ConnectionStatus.connected,
    since: DateTime.now().subtract(ago),
  );

  testWidgets('not before 3 seconds, and not much later', (tester) async {
    expect(due(), isFalse);
    connect();
    expect(due(), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(due(), isFalse);
    await tester.pump(const Duration(milliseconds: 500));
    expect(due(), isTrue);
  });

  testWidgets('a new connection waits again', (tester) async {
    connect();
    await tester.pump(configNavDelay);
    expect(due(), isTrue);

    connection.show(ConnectionStatus.loading);
    expect(due(), isFalse);
    // The old wait must not end this one early.
    connect();
    await tester.pump(const Duration(seconds: 2));
    connection.show(ConnectionStatus.disconnected);
    connect();
    await tester.pump(const Duration(seconds: 2));
    expect(due(), isFalse);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(due(), isTrue);
  });

  testWidgets('one made before the app started shows at once', (tester) async {
    connect(const Duration(hours: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(due(), isTrue);
  });

  testWidgets('a clock set back does not make it wait longer', (tester) async {
    connect(const Duration(hours: -1));
    expect(due(), isFalse);
    await tester.pump(configNavDelay);
    expect(due(), isTrue);
  });
}
