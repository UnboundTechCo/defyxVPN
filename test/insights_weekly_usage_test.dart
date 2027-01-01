import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/chart_tooltip.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/premium_glass.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/usage_panel.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_card.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/weekly_usage_day.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

// What the apps sent and received on each of the last seven days, which lies
// under glass with a lock for users without Premium.
void main() {
  final now = DateTime.now();
  final card = find.byType(WeeklyUsageCard);
  final glass = find.byType(PremiumGlass);
  final days = find.byType(WeeklyUsageDay);

  Finder inPill(String text) => find.descendant(
    of: find.descendant(of: card, matching: find.byType(ChartTooltip)),
    matching: find.text(text),
  );

  /// 2.4 GB yesterday and 860 MB today.
  final twoDays = const InsightsHistory().addData(
    [
      DataUse(
        since: 1,
        appsDown: 2000000000,
        appsUp: 400000000,
        until: DateTime(now.year, now.month, now.day - 1, 12),
      ),
      const DataUse(since: 2, appsDown: 800000000, appsUp: 60000000),
    ],
    counted: const [],
    now: now,
  );

  Future<void> show(
    WidgetTester tester, {
    bool? premium = true,
    InsightsHistory? history,
    String language = 'en',
  }) => pumpInsights(
    tester,
    status: ConnectionStatus.disconnected,
    summary: InsightsSummary.from(history ?? twoDays, now),
    locale: Locale(language),
    size: const Size(393, 1400),
    premium: premium,
  );

  testWidgets('Premium: the sum of today, and of another day on a tap', (
    tester,
  ) async {
    await show(tester);
    expect(days, findsNWidgets(7));
    expect(glass, findsNothing);
    expect(inPill('860 MB'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('upload 400 MB, download 2 GB')),
      findsOneWidget,
    );
    await tester.tap(days.at(5));
    await tester.pumpAndSettle();
    expect(inPill('2.4 GB'), findsOneWidget);
  });

  testWidgets(
    'without Premium: a lock on glass, which opens the Premium page',
    (tester) async {
      await show(tester, premium: false);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      // The glass covers all of the chart, and nobody sees or hears an amount.
      final covered = tester.getRect(glass);
      for (var i = 0; i < 7; i++) {
        final day = tester.getRect(days.at(i));
        expect(covered.expandToInclude(day), covered);
      }
      expect(inPill('860 MB'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('download 2 GB')), findsNothing);
      expect(
        find.bySemanticsLabel('Weekly usage: Premium only'),
        findsOneWidget,
      );

      await tester.tapAt(covered.bottomLeft + const Offset(15, -15));
      await tester.pumpAndSettle();
      expect(find.text('premium page'), findsOneWidget);
    },
  );

  testWidgets('without Premium: the keyboard opens the Premium page too', (
    tester,
  ) async {
    await show(tester, premium: false);
    Focus.of(
      tester.element(find.byIcon(Icons.lock_outline_rounded)),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('premium page'), findsOneWidget);
  });

  testWidgets('no lock while the app doesn\'t know yet', (tester) async {
    await show(tester, premium: null);
    expect(card, findsOneWidget);
    expect(glass, findsNothing);
  });

  testWidgets('nothing counted yet: days without bars or a sum', (
    tester,
  ) async {
    await show(tester, history: const InsightsHistory());
    expect(days, findsNWidgets(7));
    expect(
      find.descendant(of: card, matching: find.byType(ChartTooltip)),
      findsNothing,
    );
  });

  testWidgets('in Persian it is on the right, its days left to right', (
    tester,
  ) async {
    await show(tester, language: 'fa');
    expect(inPill('860 مگ'), findsOneWidget);
    expect(
      tester.getCenter(days.first).dx,
      lessThan(tester.getCenter(days.last).dx),
    );
    final panels = find.byType(UsagePanel);
    expect(
      tester.getRect(panels.first).right,
      lessThan(tester.getRect(panels.last).left),
    );
  });
}
