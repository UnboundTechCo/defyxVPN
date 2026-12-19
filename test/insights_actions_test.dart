import 'dart:async';

import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/pulse.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/insights_harness.dart';

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);

  Finder check(String name, String state) =>
      find.bySemanticsLabel('$name: $state');

  testWidgets('the location check pulses while the exit country loads', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
      settle: false,
      overrides: [
        flagProvider.overrideWith((ref) => Completer<String>().future),
      ],
    );
    final pulsing = tester
        .widgetList<Pulse>(find.byType(Pulse))
        .where((p) => p.active);
    expect(pulsing, hasLength(1));
    expect(check('Location is hidden', 'not checked yet'), findsOneWidget);
  });

  testWidgets('clear history asks, then deletes', (tester) async {
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{}'});
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    await tester.scrollUntilVisible(find.text('Clear history'), 200);
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(UsageHistoryStore.key), isFalse);
  });
}
