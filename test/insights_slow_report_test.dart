// On a slow network the core's answers take a while: a check turns until it
// is answered, also between two tries, and gives up with a dash. Nothing
// turns the shield amber before that.
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_mark.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_spinner.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

/// Each answer takes ten seconds, as the core's probes at most: an open one
/// [open] times, then [last].
class _SlowPort implements SecurityReportPort {
  _SlowPort({required this.open, required this.last});

  final int open;
  final SecurityReport last;
  int calls = 0;

  @override
  Future<SecurityReport> getSecurityReport() async {
    final answer = calls++ < open
        ? const SecurityReport(dnsActive: true)
        : last;
    await Future<void>.delayed(const Duration(seconds: 10));
    return answer;
  }
}

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);
  final spinners = find.byType(CheckSpinner);

  Finder secure() => find.bySemanticsLabel('Your connection is secure');
  Finder check(String name, String state) =>
      find.bySemanticsLabel('$name: $state');

  int dashes(WidgetTester tester) => tester
      .widgetList<CheckMark>(find.byType(CheckMark))
      .where((mark) => mark.dash)
      .length;

  Future<_SlowPort> pump(
    WidgetTester tester, {
    required int open,
    required SecurityReport last,
    String home = 'ir',
  }) async {
    final port = _SlowPort(open: open, last: last);
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      settle: false,
      reportPort: port,
      overrides: [homeCountryProvider.overrideWith((ref) async => home)],
    );
    return port;
  }

  /// One wait before the core is asked again, and its answer.
  Future<void> nextTry(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
  }

  /// Leaves the screen while an answer is on its way: it is let go, and
  /// nothing is asked again.
  Future<void> leave(WidgetTester tester, _SlowPort port) async {
    final calls = port.calls;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
    expect(port.calls, calls);
  }

  testWidgets('open checks turn, also between tries, until answered', (
    tester,
  ) async {
    final port = await pump(
      tester,
      open: 1,
      last: const SecurityReport(
        dnsActive: true,
        noDnsLeaks: true,
        locationHidden: true,
        ipHidden: true,
      ),
    );
    // DNS, leaks and IP; the time zone already answers for the location.
    expect(spinners, findsNWidgets(3));

    // The first answer leaves two open: they keep turning, and what was
    // answered stays while the core is asked again.
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(check('DNS is active', 'passed'), findsOneWidget);
    expect(check('IP is hidden', 'still checking'), findsOneWidget);
    expect(spinners, findsNWidgets(2));
    await tester.pump(const Duration(seconds: 30));
    expect(port.calls, 2);
    expect(check('DNS is active', 'passed'), findsOneWidget);
    expect(spinners, findsNWidgets(2));
    expect(dashes(tester), 0);

    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(check('IP is hidden', 'passed'), findsOneWidget);
    expect(spinners, findsNothing);
  });

  testWidgets('at home: amber only once the tries are over; a late answer '
      'still counts', (tester) async {
    final port = await pump(
      tester,
      home: 'de',
      open: securityReportTries,
      last: const SecurityReport(
        dnsActive: true,
        locationHidden: false,
        ipHidden: true,
      ),
    );
    expect(secure(), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
    for (var tries = 1; tries < securityReportTries; tries++) {
      expect(secure(), findsOneWidget);
      expect(check('Location is hidden', 'still checking'), findsOneWidget);
      await nextTry(tester);
    }

    expect(port.calls, securityReportTries);
    expect(spinners, findsNothing);
    expect(secure(), findsNothing);
    expect(check('Location is hidden', 'not protected'), findsOneWidget);
    expect(check('IP is hidden', 'not checked yet'), findsOneWidget);
    expect(dashes(tester), 2);

    await nextTry(tester);
    expect(secure(), findsOneWidget);
    expect(check('Same country as you', 'Your IP is hidden'), findsOneWidget);
    expect(check('IP is hidden', 'passed'), findsOneWidget);
  });

  testWidgets('the sheet says that a check is still open', (tester) async {
    final port = await pump(tester, open: 9, last: SecurityReport.unmeasured);
    await tester.tap(check('IP is hidden', 'still checking'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('IP is hidden: still checking'), findsOneWidget);
    expect(find.text('Your IP is hidden'), findsNothing);
    await leave(tester, port);
  });

  testWidgets('with motion off the arc shows, and nothing turns', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final port = await pump(tester, open: 9, last: SecurityReport.unmeasured);
    expect(spinners, findsNWidgets(3));
    expect(
      tester.widgetList<CheckSpinner>(spinners).every((s) => s.still),
      isTrue,
    );
    expect(tester.binding.transientCallbackCount, 0);
    await leave(tester, port);
  });
}
