import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/data_use_card.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/data_use.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

// The card with the data that went through Defyx: the apps' part, and what
// Defyx needed for itself, which is never fully known.
void main() {
  final now = DateTime.now();
  final card = find.byType(DataUseCard);
  // The weekly usage has today's amount too.
  Finder inCard(String text) =>
      find.descendant(of: card, matching: find.text(text));

  Future<void> show(
    WidgetTester tester,
    int apps, {
    int? own,
    String language = 'en',
  }) {
    final history = const InsightsHistory().addData(
      [DataUse(since: 1, appsDown: apps, ownDown: own)],
      counted: const [],
      now: now,
    );
    return pumpInsights(
      tester,
      status: ConnectionStatus.disconnected,
      summary: InsightsSummary.from(history, now),
      locale: Locale(language),
    );
  }

  testWidgets('both parts, ours as "at least"', (tester) async {
    await show(tester, 2400000000, own: 3200000);
    expect(find.text('DATA USE'), findsOneWidget);
    expect(find.text('Your apps'), findsOneWidget);
    expect(inCard('2.4 GB'), findsOneWidget);
    expect(find.text('Defyx itself'), findsOneWidget);
    expect(find.text('at least 3.2 MB'), findsOneWidget);
  });

  testWidgets('while nothing is known of ours, its row is missing', (
    tester,
  ) async {
    await show(tester, 860000000);
    expect(inCard('860 MB'), findsOneWidget);
    expect(find.text('Defyx itself'), findsNothing);
  });

  testWidgets('nothing counted: no card', (tester) async {
    await show(tester, 0);
    expect(card, findsNothing);
    // Too little to say.
    await show(tester, 99999, own: 2072);
    expect(card, findsNothing);
  });

  testWidgets('a tap says what it means', (tester) async {
    await show(tester, 860000000);
    await tester.ensureVisible(find.text('DATA USE'));
    await tester.tap(find.text('DATA USE'));
    await tester.pumpAndSettle();
    expect(find.textContaining('in the last 14 days'), findsOneWidget);
  });

  testWidgets('in Persian the names are on the right', (tester) async {
    await show(tester, 2400000000, own: 3200000, language: 'fa');
    expect(find.text('حداقل 3.2 مگ'), findsOneWidget);
    final name = tester.getRect(find.text('برنامه‌هات'));
    final amount = tester.getRect(inCard('2.4 گیگ'));
    expect(amount.right, lessThan(name.left));
  });

  test('amounts read as people say them', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    String amount(int bytes) => DataUseCard.amount(l10n, bytes);
    expect(amount(0), '0 MB');
    expect(amount(100000), '0.1 MB');
    expect(amount(9940000), '9.9 MB');
    expect(amount(9960000), '10 MB');
    expect(amount(123456789), '123 MB');
    expect(amount(999400000), '999 MB');
    expect(amount(999600000), '1 GB');
    expect(amount(12345000000), '12 GB');
    expect(amount(1140000000000), '1,140 GB');
  });
}
