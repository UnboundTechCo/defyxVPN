// The "No DNS leaks" check's sheet says Defyx tests it with its own
// service while connected, no longer that the test is coming soon, in
// English and in Persian.
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/insights_harness.dart';

void main() {
  final now = DateTime.now();
  final weeks = InsightsSummary.from(sampleHistory(now), now);

  for (final (language, row, says, notSays) in [
    ('en', 'No DNS leaks: not protected', 'its own service', 'coming soon'),
    ('fa', 'DNS نشت نمی‌کنه: محافظت نمی‌شه', 'سرویس خودش', 'به‌زودی'),
  ]) {
    testWidgets('the DNS leak sheet explains the test ($language)', (
      tester,
    ) async {
      await pumpInsights(
        tester,
        status: ConnectionStatus.disconnected,
        summary: weeks,
        locale: Locale(language),
      );
      await tester.tap(find.bySemanticsLabel(row));
      await tester.pumpAndSettle();
      expect(find.textContaining(says), findsOneWidget);
      expect(find.textContaining(notSays), findsNothing);
    });
  }
}
