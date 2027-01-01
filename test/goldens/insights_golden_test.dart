// Golden: the Insights screen as Figma "Insights" draws it, secure
// (connected abroad) and not secure (disconnected), in English and in
// Persian, where the shield, the checks, the chart and the cards keep their
// sides. Then the page's end, whose weekly usage is under glass without
// Premium.
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';
import '../helpers/insights_harness.dart';
import 'golden_harness.dart';

void main() {
  final now = DateTime(2026, 10, 31, 18);
  final weeks = InsightsSummary.from(withData(sampleHistory(now), now), now);

  for (final (name, status) in [
    ('secure', ConnectionStatus.connected),
    ('not_secure', ConnectionStatus.disconnected),
  ]) {
    for (final language in ['en', 'fa']) {
      final file = language == 'en' ? name : '${name}_$language';
      testWidgets('insights $file', (tester) async {
        await loadAppFonts();
        useAppFontFor(language);
        await pumpGolden(
          tester,
          const InsightsScreen(),
          device: GoldenDevice.phone,
          locale: Locale(language),
          overrides: insightsOverrides(status, weeks, live: sampleLive),
          settle: const Duration(seconds: 2),
        );
        await expectLater(
          find.byType(InsightsScreen),
          matchesGoldenFile(goldenFile('insights_$file', GoldenDevice.phone)),
        );
      }, skip: goldenSkip != false);
    }
  }

  for (final (name, status, premium) in [
    ('premium', ConnectionStatus.connected, true),
    ('locked', ConnectionStatus.connected, false),
    ('locked_off', ConnectionStatus.disconnected, false),
  ]) {
    for (final language in ['en', 'fa']) {
      final file =
          'insights_usage_$name${language == 'en' ? '' : '_$language'}';
      testWidgets(file, (tester) async {
        await loadAppFonts();
        useAppFontFor(language);
        await pumpGolden(
          tester,
          const InsightsScreen(),
          device: GoldenDevice.phone,
          locale: Locale(language),
          overrides: insightsOverrides(
            status,
            weeks,
            premium: premium,
            live: sampleLive,
          ),
          settle: const Duration(seconds: 2),
        );
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await tester.pump();
        await expectLater(
          find.byType(InsightsScreen),
          matchesGoldenFile(goldenFile(file, GoldenDevice.phone)),
        );
      }, skip: goldenSkip != false);
    }
  }
}
