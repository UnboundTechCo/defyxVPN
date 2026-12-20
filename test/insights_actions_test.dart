import 'dart:async';

import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/pulse.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' show Dialog;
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

  // toastification is global and keeps its overlay, so Cancel and Confirm
  // are tried in one test, on one tree.
  testWidgets('clear history asks in a toast: Cancel keeps it, Confirm '
      'deletes it', (tester) async {
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{}'});
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: weeks,
    );
    const question =
        "Delete the Defyx history on this device? You can't undo this.";
    Future<void> ask() async {
      await tester.scrollUntilVisible(find.text('Clear history'), 200);
      await tester.tap(find.text('Clear history'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text(question), findsOneWidget);
    }

    final prefs = await SharedPreferences.getInstance();
    await ask();
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);
    expect(prefs.containsKey(UsageHistoryStore.key), isTrue);

    await ask();
    await tester.tap(find.text('CONFIRM'));
    await tester.pumpAndSettle();
    expect(find.text(question), findsNothing);
    expect(prefs.containsKey(UsageHistoryStore.key), isFalse);
  });
}
