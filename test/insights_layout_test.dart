// The Insights screen on every kind of screen the app runs on, in English
// and in Persian: nothing overflows, Persian mirrors the shield and checks,
// and TV (no history) shows only the headline, the shield and the checks.
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/activity_chart.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_mark.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_row.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/live_data_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_checklist.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/top_shares_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_card.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

const _screens = <(String, Size)>[
  ('small phone', Size(320, 568)),
  ('phone', Size(360, 780)),
  ('design phone', Size(393, 852)),
  ('large phone', Size(430, 932)),
  ('phone in landscape', Size(844, 390)),
  ('narrow landscape', Size(600, 360)),
  ('small tablet', Size(601, 962)),
  ('tablet', Size(768, 1024)),
  ('large tablet', Size(1024, 768)),
  ('tv', Size(960, 540)),
  ('desktop', Size(1440, 900)),
];

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(withData(sampleHistory(now), now), now);

  for (final (name, size) in _screens) {
    for (final language in ['en', 'fa']) {
      testWidgets('fits a $name ($language)', (tester) async {
        for (final status in [
          ConnectionStatus.connected,
          ConnectionStatus.disconnected,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await pumpInsights(
            tester,
            status: status,
            summary: weeks,
            size: size,
            locale: Locale(language),
            // The lock needs room too.
            premium: status == ConnectionStatus.connected,
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(DataUseCard), findsOneWidget);
          expect(find.byType(LiveDataCard), findsOneWidget);
          expect(find.byType(WeeklyUsageCard), findsOneWidget);
        }
      });
    }
  }

  for (final status in [
    ConnectionStatus.disconnected,
    ConnectionStatus.loading,
    ConnectionStatus.connected,
  ]) {
    testWidgets('the shield is centered on the checks (${status.name})', (
      tester,
    ) async {
      await pumpInsights(tester, status: status, summary: weeks, settle: false);
      final shield = tester.getCenter(find.byType(SecurityShield)).dy;
      final checks = tester.getCenter(find.byType(SecurityChecklist)).dy;
      expect(shield, closeTo(checks, 1));
    });
  }

  testWidgets('in Persian the shield is on the right, the checks left', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      locale: const Locale('fa'),
    );
    final shield = tester.getRect(find.byType(SecurityShield));
    for (final row in tester.widgetList(find.byType(CheckRow))) {
      final at = find.byWidget(row);
      expect(tester.getRect(at).right, lessThan(shield.left));
      // The circle leads from the right.
      Rect part(Type type) =>
          tester.getRect(find.descendant(of: at, matching: find.byType(type)));
      expect(part(CheckMark).left, greaterThanOrEqualTo(part(Text).right));
    }
    expect(find.text('رفیق مطمئنته'), findsOneWidget);
  });

  testWidgets('without a history (TV) only the checks show', (tester) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      history: false,
    );
    expect(find.byType(CheckRow), findsNWidgets(5));
    expect(find.byType(SecurityShield), findsOneWidget);
    expect(find.byType(ActivityChart), findsNothing);
    expect(find.byType(DataUseCard), findsNothing);
    expect(find.byType(LiveDataCard), findsNothing);
    expect(find.byType(WeeklyUsageCard), findsNothing);
    expect(find.byType(TopSharesCard), findsNothing);
    expect(find.text('Clear history'), findsNothing);
  });
}
