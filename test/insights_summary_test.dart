import 'dart:convert';

import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 18, 15);

  test('7 days ending today, oldest first', () {
    final summary = InsightsSummary.from(const InsightsHistory(), now);
    expect(summary.days, hasLength(7));
    expect(summary.days.first, DateTime(2026, 12, 12));
    expect(summary.days.last, DateTime(2026, 12, 18));
    expect(summary.hasActivity, isFalse);
    expect(summary.typicalConnectTime, isNull);
  });

  test('protected time is split at midnight', () {
    final history = const InsightsHistory().addProtected(
      DateTime(2026, 12, 16, 23),
      DateTime(2026, 12, 17, 1),
    );
    final summary = InsightsSummary.from(history, now);
    expect(summary.daily[4], const Duration(hours: 1));
    expect(summary.daily[5], const Duration(hours: 1));
    expect(summary.protectedTotal, const Duration(hours: 2));
  });

  test('attempts give the success rate, connect time and methods', () {
    final at = DateTime(2026, 12, 18, 9);
    final history = const InsightsHistory()
        .addAttempt(
          at,
          connected: true,
          method: 'XRAY',
          took: const Duration(seconds: 4),
        )
        .addAttempt(
          at,
          connected: true,
          method: 'XRAY',
          took: const Duration(seconds: 8),
        )
        .addAttempt(at, connected: false, method: 'WARP')
        .addAttempt(
          at,
          connected: true,
          method: 'WARP',
          took: const Duration(seconds: 12),
        )
        .addAttempt(at, connected: false, method: '');
    final summary = InsightsSummary.from(history, now);
    expect(summary.attempts, 5);
    expect(summary.successes, 3);
    expect(summary.typicalConnectTime, const Duration(seconds: 8));
    expect(summary.methods.map((m) => m.name), ['XRAY', 'WARP']);
    expect(summary.methods.last, (name: 'WARP', attempts: 2, successes: 1));
  });

  test('pruning keeps a week; old speeds go too; newest speed first', () {
    final history = const InsightsHistory()
        .addProtected(DateTime(2026, 12, 1, 9), DateTime(2026, 12, 1, 10))
        .addSpeed(
          const SpeedRecord(day: '2026-12-01', download: 1, upload: 1, ping: 1),
        )
        .addSpeed(
          const SpeedRecord(day: '2026-12-17', download: 2, upload: 1, ping: 1),
        )
        .addSpeed(
          const SpeedRecord(day: '2026-12-18', download: 3, upload: 1, ping: 1),
        )
        .pruned(now);
    expect(history.days, isEmpty);
    final summary = InsightsSummary.from(history, now);
    expect(summary.speeds.map((s) => s.download), [3, 2]);
  });

  test('the history survives JSON; holds no times of day', () {
    final history = const InsightsHistory()
        .addProtected(DateTime(2026, 12, 18, 9, 41), DateTime(2026, 12, 18, 10))
        .addAttempt(
          DateTime(2026, 12, 18, 9, 41),
          connected: true,
          method: 'XRAY',
        );
    final json = jsonEncode(history.toJson());
    expect(json, isNot(contains('09:41')));
    expect(json, isNot(contains('T09')));
    final back = InsightsHistory.fromJson(jsonDecode(json));
    final summary = InsightsSummary.from(back, now);
    expect(summary.protectedTotal, const Duration(minutes: 19));
    expect(summary.successes, 1);
    expect(InsightsHistory.fromJson('nope').days, isEmpty);
  });
}
