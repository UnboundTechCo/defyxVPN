// The Insights screen looks like the other pages: their headline, margins,
// background and info sheet; unticked checks at half opacity.

import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/check_row.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/share_row.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/widgets/defyx_headline.dart';
import 'package:defyx_vpn/shared/widgets/info_sheet.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);

  testWidgets('the headline is the other pages\', 45 under the top, 24 in', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    final headline = tester.getRect(find.byType(DefyxHeadline));
    expect(headline.top, closeTo(45, 1));
    expect(headline.left, closeTo(24, 1));
  });

  for (final status in [
    ConnectionStatus.connected,
    ConnectionStatus.disconnected,
  ]) {
    testWidgets('the background follows the connection: ${status.name}', (
      tester,
    ) async {
      await pumpInsights(tester, status: status, summary: weeks);
      final background = tester.widget<MainScreenBackground>(
        find.byType(MainScreenBackground),
      );
      expect(background.tone, status.backgroundTone);
    });
  }

  testWidgets('a check that isn\'t ticked is at half opacity', (tester) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.disconnected,
      summary: weeks,
    );
    for (final row in tester.widgetList<CheckRow>(find.byType(CheckRow))) {
      final text = tester.widget<Text>(
        find.descendant(of: find.byWidget(row), matching: find.byType(Text)),
      );
      final style = DefaultTextStyle.of(
        tester.element(find.byWidget(text)),
      ).style;
      expect(style.color!.a, closeTo(0.5, 0.01));
    }
  });

  testWidgets('connected, the top lists\' bars stand out from the '
      'background wherever they are on the screen', (tester) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    final rows = tester.widgetList<ShareRow>(find.byType(ShareRow));
    expect(rows, isNotEmpty);
    for (final row in rows) {
      for (final background in [
        AppColors.topGradient,
        AppColors.bottomGradientConnected,
      ]) {
        final a = row.color.computeLuminance() + 0.05;
        final b = background.computeLuminance() + 0.05;
        expect(a / b, greaterThan(2));
      }
    }
  });

  testWidgets('a part explains itself in the app\'s info sheet', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    await tester.tap(find.byType(SecurityShield));
    await tester.pumpAndSettle();
    expect(find.byType(InsightsExplainer), findsOneWidget);
    expect(find.byType(InfoSheetFrame), findsOneWidget);
    expect(find.byType(InfoSheetDoneButton), findsOneWidget);
    // Off TV the button isn't focused, so it isn't drawn raised, like the
    // subscription usage sheet's.
    expect(
      tester
          .widget<InfoSheetDoneButton>(find.byType(InfoSheetDoneButton))
          .autofocus,
      isFalse,
    );
  });
}
