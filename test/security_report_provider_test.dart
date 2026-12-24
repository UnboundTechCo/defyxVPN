// The security report is asked for only while connected, again when the
// connection method changes, and again while a check is unanswered.
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePort implements SecurityReportPort {
  /// The answers in turn; the last one stays.
  List<SecurityReport> answers = [_complete];
  int calls = 0;

  @override
  Future<SecurityReport> getSecurityReport() async =>
      answers[(calls++).clamp(0, answers.length - 1)];
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.disconnected);

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

const _retry = Duration(milliseconds: 20);
const _complete = SecurityReport(
  dnsActive: true,
  locationHidden: true,
  ipHidden: true,
);

void main() {
  late _FakePort port;
  late ProviderContainer container;

  setUp(() {
    port = _FakePort();
    container = ProviderContainer(
      overrides: [
        securityReportPortProvider.overrideWithValue(port),
        connectionStateProvider.overrideWith(_Connection.new),
        securityReportRetryProvider.overrideWithValue(_retry),
      ],
    );
    container.listen(securityReportProvider, (_, _) {});
  });
  tearDown(() => container.dispose());

  _Connection connection() =>
      container.read(connectionStateProvider.notifier) as _Connection;

  test('not connected: unmeasured, without asking the core', () async {
    expect(
      await container.read(securityReportProvider.future),
      SecurityReport.unmeasured,
    );
    expect(port.calls, 0);
  });

  test('asks once connected, and again after a method change', () async {
    connection().set(ConnectionStatus.connected);
    expect(await container.read(securityReportProvider.future), _complete);
    expect(port.calls, 1);

    container.read(groupStateProvider.notifier).setGroupName('xray');
    await container.read(securityReportProvider.future);
    expect(port.calls, 2);

    connection().set(ConnectionStatus.disconnected);
    expect(
      await container.read(securityReportProvider.future),
      SecurityReport.unmeasured,
    );
    expect(port.calls, 2);
  });

  test(
    'an incomplete report is asked for again until it is complete',
    () async {
      port.answers = [const SecurityReport(dnsActive: true), _complete];
      connection().set(ConnectionStatus.connected);
      await container.read(securityReportProvider.future);
      expect(port.calls, 1);

      await Future<void>.delayed(_retry * 2);
      expect(await container.read(securityReportProvider.future), _complete);
      expect(port.calls, 2);

      await Future<void>.delayed(_retry * 3);
      expect(port.calls, 2);
    },
  );

  test('pending through the first tries, then asked again quietly', () async {
    container.listen(securityReportPendingProvider, (_, _) {});
    bool pending() => container.read(securityReportPendingProvider);
    Future<void> answers(int calls) async {
      while (port.calls < calls) {
        await Future<void>.delayed(_retry ~/ 4);
      }
      await container.read(securityReportProvider.future);
    }

    port.answers = [const SecurityReport(dnsActive: true)];
    connection().set(ConnectionStatus.connected);
    expect(pending(), isTrue);
    await answers(securityReportTries - 1);
    expect(pending(), isTrue);
    await answers(securityReportTries);
    expect(pending(), isFalse);
    await answers(securityReportTries + 1);
    expect(pending(), isFalse);

    // Another method is another connection: the tries start again.
    container.read(groupStateProvider.notifier).setGroupName('xray');
    expect(pending(), isTrue);
    await container.read(securityReportProvider.future);
    expect(pending(), isTrue);

    port.answers = [_complete];
    await answers(port.calls + 1);
    expect(pending(), isFalse);
  });

  test('no asking again once disconnected', () async {
    port.answers = [SecurityReport.unmeasured];
    connection().set(ConnectionStatus.connected);
    await container.read(securityReportProvider.future);
    connection().set(ConnectionStatus.disconnected);
    await container.read(securityReportProvider.future);
    await Future<void>.delayed(_retry * 3);
    expect(port.calls, 1);
  });
}
