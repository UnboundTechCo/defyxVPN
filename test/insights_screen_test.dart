import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/data/usage_history_store.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tile_action.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/insights_harness.dart';

void main() {
  final now = DateTime.now();
  final week = InsightsSummary.from(sampleHistory(now), now);
  final empty = InsightsSummary.from(const InsightsHistory(), now);

  testWidgets('connected: measured checks, exit country and the week', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: week,
    );
    expect(find.text('yours to trust'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(3));
    expect(find.text('Sites see you in Germany'), findsOneWidget);
    expect(find.text('Connected 11 of 15 tries'), findsOneWidget);
    expect(find.text('XRAY', skipOffstage: false), findsOneWidget);
    expect(find.text('100%', skipOffstage: false), findsOneWidget);
    expect(find.textContaining('24.9', skipOffstage: false), findsOneWidget);
    expect(find.text('Connect'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disconnected: not protected, and Connect goes home to connect', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.disconnected,
      summary: empty,
    );
    expect(find.text('not protected'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(3));
    expect(find.textContaining('Sites see you'), findsNothing);
    expect(
      find.text('No activity yet. Connect and it shows up here.'),
      findsOneWidget,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Connect')),
    );
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    expect(container.read(vpnTileActionProvider), VpnTileAction.connect);
    expect(find.text(DefyxVPNRoutes.main.name), findsOneWidget);
  });

  testWidgets('clear history asks, then deletes', (tester) async {
    SharedPreferences.setMockInitialValues({UsageHistoryStore.key: '{}'});
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: week,
    );
    await tester.scrollUntilVisible(find.text('Clear history'), 200);
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(UsageHistoryStore.key), isFalse);
  });

  testWidgets('Persian lays out without overflow', (tester) async {
    for (final status in [ConnectionStatus.connected, ConnectionStatus.error]) {
      await tester.pumpWidget(const SizedBox());
      await pumpInsights(
        tester,
        status: status,
        summary: week,
        locale: const Locale('fa'),
      );
      expect(tester.takeException(), isNull);
    }
    expect(find.text('امن نیستی'), findsOneWidget);
  });
}
