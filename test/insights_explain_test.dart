// The Insights shield opens the VPN page and connects there while the VPN
// is off, and explains itself otherwise; checks and section headings explain what they show; a note
// says Insights is Premium, free for now, to users who aren't Premium.
import 'package:defyx_vpn/features/insights/application/insights_connect.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);

  Future<int Function()> pump(
    WidgetTester tester,
    ConnectionStatus status, {
    bool? premium,
  }) async {
    var connects = 0;
    await pumpInsights(
      tester,
      status: status,
      summary: weeks,
      overrides: [
        insightsConnectProvider.overrideWithValue((_) async => connects++),
        premiumStatusProvider.overrideWithValue(premium),
      ],
    );
    return () => connects;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
  }

  testWidgets('off: a tap opens the VPN page and connects there', (
    tester,
  ) async {
    final connects = await pump(tester, ConnectionStatus.disconnected);
    // No caption says so (Figma has none).
    expect(find.text('Tap the lock to connect'), findsNothing);
    await tester.tap(find.byType(SecurityShield));
    await tester.pumpAndSettle();
    expect(connects(), 1);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Your shield'), findsNothing);
  });

  testWidgets('on TV the shield connects with the remote', (tester) async {
    final connects = await pump(tester, ConnectionStatus.disconnected);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(connects(), 1);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('connecting: says so; connected: a tap explains the shield', (
    tester,
  ) async {
    final connects = await pump(tester, ConnectionStatus.loading);
    expect(find.text('Connecting'), findsOneWidget);
    await tester.tap(find.byType(SecurityShield));
    await tester.pumpAndSettle();
    expect(connects(), 0);
    expect(find.text('home'), findsNothing);
    expect(find.text('Your shield'), findsOneWidget);
    expect(find.text("Your connection isn't secure"), findsOneWidget);
    await close(tester);
    expect(find.text('Your shield'), findsNothing);
  });

  testWidgets('connected: no caption, and a check explains itself', (
    tester,
  ) async {
    await pump(tester, ConnectionStatus.connected);
    expect(find.text('Tap the lock to connect'), findsNothing);
    expect(find.text('Connecting'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Location is hidden: passed'));
    await tester.pumpAndSettle();
    expect(
      find.text('Websites see a different country than the one you\'re in.'),
      findsOneWidget,
    );
    expect(find.text('Right now: passed'), findsOneWidget);
  });

  testWidgets('section headings explain their parts', (tester) async {
    await pump(tester, ConnectionStatus.connected);
    for (final (heading, info) in [
      ('Last 14 days activity', 'Tap a bar to see that day.'),
      ('Top protocols', 'The connection methods that protected you'),
      ('Top locations', 'The countries your traffic left from'),
    ]) {
      final button = find.bySemanticsLabel('About $heading');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.textContaining(info), findsOneWidget);
      await close(tester);
    }
  });

  testWidgets('the Premium note shows only to users known not Premium', (
    tester,
  ) async {
    const note = 'Premium feature, free for now';
    await pump(tester, ConnectionStatus.connected, premium: false);
    expect(find.text(note), findsOneWidget);
    await pump(tester, ConnectionStatus.connected, premium: true);
    expect(find.text(note), findsNothing);
    await pump(tester, ConnectionStatus.connected);
    expect(find.text(note), findsNothing);
  });
}
