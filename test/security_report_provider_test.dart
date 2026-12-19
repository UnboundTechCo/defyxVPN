// The security report is asked for only while connected, and again when
// the connection method changes.
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePort implements SecurityReportPort {
  int calls = 0;

  @override
  Future<SecurityReport> getSecurityReport() async {
    calls++;
    return const SecurityReport(dnsActive: true);
  }
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.disconnected);

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

void main() {
  late _FakePort port;
  late ProviderContainer container;

  setUp(() {
    port = _FakePort();
    container = ProviderContainer(
      overrides: [
        securityReportPortProvider.overrideWithValue(port),
        connectionStateProvider.overrideWith(_Connection.new),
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
    expect(
      await container.read(securityReportProvider.future),
      const SecurityReport(dnsActive: true),
    );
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
}
