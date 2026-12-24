import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'dart:async';

import 'package:defyx_vpn/features/insights/presentation/widgets/activity_bar.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_row.dart';
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

/// Answers with [first], then waits for [next].
class _SlowSecondAnswer implements SecurityReportPort {
  _SlowSecondAnswer(this.first);
  final SecurityReport first;
  final next = Completer<SecurityReport>();
  int calls = 0;

  @override
  Future<SecurityReport> getSecurityReport() async =>
      calls++ == 0 ? first : next.future;
}

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);
  final empty = InsightsSummary.from(const InsightsHistory(), now);

  Finder check(String name, String state) =>
      find.bySemanticsLabel('$name: $state');

  testWidgets('connected abroad: measured checks pass, the rest unknown', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    expect(find.text('yours to trust'), findsOneWidget);
    expect(find.bySemanticsLabel('Your connection is secure'), findsOneWidget);
    expect(check('Connected to VPN', 'passed'), findsOneWidget);
    expect(check('Location is hidden', 'passed'), findsOneWidget);
    for (final name in ['DNS is active', 'No DNS leaks', 'IP is hidden']) {
      expect(check(name, 'not checked yet'), findsOneWidget);
    }
    expect(find.text('LAST 14 DAYS ACTIVITY'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^XRAY: ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^US: ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^OTHER: ')), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the core\'s report ticks the checks it measured', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      report: const SecurityReport(
        dnsActive: true,
        locationHidden: true,
        ipHidden: false,
      ),
    );
    expect(check('DNS is active', 'passed'), findsOneWidget);
    expect(check('No DNS leaks', 'not checked yet'), findsOneWidget);
    expect(check('Location is hidden', 'passed'), findsOneWidget);
    expect(check('IP is hidden', 'not protected'), findsOneWidget);
    expect(
      find.bySemanticsLabel("Your connection isn't secure"),
      findsOneWidget,
    );
  });

  testWidgets('a server at home: the shield is secure, and the row says why', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      report: const SecurityReport(
        dnsActive: true,
        locationHidden: false,
        ipHidden: true,
      ),
    );
    expect(find.bySemanticsLabel('Your connection is secure'), findsOneWidget);
    expect(check('IP is hidden', 'passed'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Location is hidden')), findsNothing);
    final row = check('Same country as you', 'Your IP is hidden');
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Same country as you'), findsOneWidget);
    expect(find.textContaining('see the same country'), findsOneWidget);
  });

  testWidgets('asking again for an incomplete report keeps its answers', (
    tester,
  ) async {
    final port = _SlowSecondAnswer(const SecurityReport(dnsActive: true));
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      reportPort: port,
      overrides: [
        securityReportRetryProvider.overrideWithValue(
          const Duration(minutes: 1),
        ),
      ],
    );
    expect(check('DNS is active', 'passed'), findsOneWidget);
    expect(check('IP is hidden', 'not checked yet'), findsOneWidget);

    await tester.pump(const Duration(minutes: 1));
    expect(port.calls, 2);
    final rows = tester.widgetList<CheckRow>(find.byType(CheckRow));
    expect(rows.where((r) => r.measuring), isEmpty);
    expect(check('DNS is active', 'passed'), findsOneWidget);

    port.next.complete(
      const SecurityReport(
        dnsActive: true,
        locationHidden: true,
        ipHidden: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(check('IP is hidden', 'passed'), findsOneWidget);
  });

  testWidgets('disconnected: every check fails; no activity yet', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.disconnected,
      summary: empty,
    );
    expect(
      find.bySemanticsLabel("Your connection isn't secure"),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(': not protected\$')),
      findsNWidgets(5),
    );
    expect(
      find.text('No activity yet. Connect and it shows up here.'),
      findsOneWidget,
    );
    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('the pill shows today, then the day tapped', (tester) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    expect(find.text('2:35'), findsOneWidget);
    await tester.tap(find.byType(ActivityBar).at(12));
    await tester.pumpAndSettle();
    expect(find.text('1:13'), findsOneWidget);
    expect(find.text('2:35'), findsNothing);
    final bars = tester.widgetList<ActivityBar>(find.byType(ActivityBar));
    expect([for (final b in bars) b.selected].indexOf(true), 12);
  });
}
