import 'package:defyx_vpn/features/insights/domain/home_region.dart';
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<SecurityCheck, CheckResult> results(SecurityInputs inputs) => {
    for (final check in SecurityCheck.values) check: inputs.resultOf(check),
  };

  test('off the VPN every check fails and the shield is not secure', () {
    for (final status in ConnectionStatus.values) {
      if (status == ConnectionStatus.connected) continue;
      final inputs = SecurityInputs(
        status: status,
        exitCountry: 'de',
        homeCountry: 'ir',
      );
      expect(results(inputs).values.toSet(), {CheckResult.failed});
      expect(inputs.isSecure, isFalse);
    }
  });

  test('connected: only what was measured passes; the rest is unknown', () {
    const abroad = SecurityInputs(
      status: ConnectionStatus.connected,
      exitCountry: 'DE',
      homeCountry: 'ir',
    );
    expect(results(abroad), {
      SecurityCheck.connectedToVpn: CheckResult.passed,
      SecurityCheck.dnsActive: CheckResult.unknown,
      SecurityCheck.noDnsLeaks: CheckResult.unknown,
      SecurityCheck.locationHidden: CheckResult.passed,
      SecurityCheck.ipHidden: CheckResult.unknown,
    });
    expect(abroad.isSecure, isTrue);
  });

  test('the location check needs both countries, and fails at home', () {
    const sameCountry = SecurityInputs(
      status: ConnectionStatus.connected,
      exitCountry: 'ir',
      homeCountry: 'IR',
    );
    expect(
      sameCountry.resultOf(SecurityCheck.locationHidden),
      CheckResult.failed,
    );
    expect(sameCountry.isSecure, isFalse);
    // An unknown home country used to pass this check; it stays unknown.
    for (final inputs in const [
      SecurityInputs(status: ConnectionStatus.connected, exitCountry: 'de'),
      SecurityInputs(status: ConnectionStatus.connected, homeCountry: 'ir'),
      SecurityInputs(
        status: ConnectionStatus.connected,
        exitCountry: 'xx',
        homeCountry: 'ir',
      ),
    ]) {
      expect(
        inputs.resultOf(SecurityCheck.locationHidden),
        CheckResult.unknown,
      );
      expect(inputs.isSecure, isTrue);
    }
  });

  test('only the location check is measured, while the exit loads', () {
    const loading = SecurityInputs(
      status: ConnectionStatus.connected,
      homeCountry: 'ir',
      exitPending: true,
    );
    expect(
      [
        for (final c in SecurityCheck.values)
          if (loading.isMeasuring(c)) c,
      ],
      [SecurityCheck.locationHidden],
    );
    const off = SecurityInputs(
      status: ConnectionStatus.loading,
      exitPending: true,
    );
    expect(SecurityCheck.values.where(off.isMeasuring), isEmpty);
  });

  test('time zones map to countries', () {
    expect(HomeRegion.ofTimeZone('Asia/Tehran'), 'ir');
    expect(HomeRegion.ofTimeZone('Mars/Olympus'), isNull);
  });
}
