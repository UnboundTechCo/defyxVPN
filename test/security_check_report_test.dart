// The checks follow the core's report: measured true passes, false fails,
// unmeasured stays unknown (pulsing while it is asked for); the location
// falls back to the time-zone rule when the core doesn't report it.
import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<SecurityCheck, CheckResult> results(SecurityInputs inputs) => {
    for (final check in SecurityCheck.values) check: inputs.resultOf(check),
  };

  test('measured checks pass or fail as the core says', () {
    const inputs = SecurityInputs(
      status: ConnectionStatus.connected,
      report: SecurityReport(
        dnsActive: true,
        noDnsLeaks: false,
        locationHidden: true,
        ipHidden: true,
      ),
    );
    expect(results(inputs), {
      SecurityCheck.connectedToVpn: CheckResult.passed,
      SecurityCheck.dnsActive: CheckResult.passed,
      SecurityCheck.noDnsLeaks: CheckResult.failed,
      SecurityCheck.locationHidden: CheckResult.passed,
      SecurityCheck.ipHidden: CheckResult.passed,
    });
    expect(inputs.isSecure, isFalse);
  });

  test('the core decides the location over the time zone', () {
    const inputs = SecurityInputs(
      status: ConnectionStatus.connected,
      report: SecurityReport(locationHidden: false),
      exitCountry: 'de',
      homeCountry: 'ir',
    );
    expect(inputs.resultOf(SecurityCheck.locationHidden), CheckResult.failed);
  });

  test('at home: no fault while the address is hidden, else it fails', () {
    SecurityInputs atHome(SecurityReport report, {bool pending = false}) =>
        SecurityInputs(
          status: ConnectionStatus.connected,
          report: report,
          reportPending: pending,
          exitCountry: 'de',
          homeCountry: 'de',
        );
    for (final (inputs, location, secure) in [
      // The core compared the countries, or only the time zone did.
      (
        atHome(const SecurityReport(locationHidden: false, ipHidden: true)),
        CheckResult.sameCountry,
        true,
      ),
      (
        atHome(const SecurityReport(ipHidden: true)),
        CheckResult.sameCountry,
        true,
      ),
      // The address shows, or nothing says that it doesn't.
      (
        atHome(const SecurityReport(locationHidden: false, ipHidden: false)),
        CheckResult.failed,
        false,
      ),
      (atHome(SecurityReport.unmeasured), CheckResult.failed, false),
      // The core hasn't answered yet: no alarm before it does.
      (
        atHome(SecurityReport.unmeasured, pending: true),
        CheckResult.unknown,
        true,
      ),
    ]) {
      expect(inputs.resultOf(SecurityCheck.locationHidden), location);
      expect(inputs.isSecure, secure);
    }
    // Another check that failed still counts.
    final leaking = atHome(
      const SecurityReport(
        noDnsLeaks: false,
        locationHidden: false,
        ipHidden: true,
      ),
    );
    expect(leaking.isSecure, isFalse);
  });

  test('an older core: the location from the time zone, the rest unknown', () {
    const inputs = SecurityInputs(
      status: ConnectionStatus.connected,
      exitCountry: 'de',
      homeCountry: 'ir',
    );
    expect(results(inputs), {
      SecurityCheck.connectedToVpn: CheckResult.passed,
      SecurityCheck.dnsActive: CheckResult.unknown,
      SecurityCheck.noDnsLeaks: CheckResult.unknown,
      SecurityCheck.locationHidden: CheckResult.passed,
      SecurityCheck.ipHidden: CheckResult.unknown,
    });
    expect(inputs.isSecure, isTrue);
  });

  test('unknown checks pulse while the report is asked for', () {
    const asking = SecurityInputs(
      status: ConnectionStatus.connected,
      report: SecurityReport(dnsActive: true),
      reportPending: true,
    );
    expect(SecurityCheck.values.where(asking.isMeasuring), [
      SecurityCheck.noDnsLeaks,
      SecurityCheck.locationHidden,
      SecurityCheck.ipHidden,
    ]);
    const off = SecurityInputs(
      status: ConnectionStatus.disconnected,
      reportPending: true,
    );
    expect(SecurityCheck.values.where(off.isMeasuring), isEmpty);
  });

  test('off the VPN every check fails, whatever the last report said', () {
    const inputs = SecurityInputs(
      status: ConnectionStatus.disconnected,
      report: SecurityReport(dnsActive: true, ipHidden: true),
    );
    expect(results(inputs).values.toSet(), {CheckResult.failed});
  });
}
