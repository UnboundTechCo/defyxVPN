import 'dart:convert';

import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 18, 15);

  InsightsHistory protect(
    InsightsHistory history,
    int minutes, {
    String method = '',
    String exit = '',
    int daysAgo = 0,
  }) {
    final from = DateTime(now.year, now.month, now.day - daysAgo, 9);
    return history.addProtected(
      from,
      from.add(Duration(minutes: minutes)),
      method: method,
      exit: exit,
    );
  }

  test('14 days ending today, oldest first', () {
    final summary = InsightsSummary.from(const InsightsHistory(), now);
    expect(summary.days, hasLength(14));
    expect(summary.days.first, DateTime(2026, 12, 5));
    expect(summary.days.last, DateTime(2026, 12, 18));
    expect(summary.hasActivity, isFalse);
    expect(summary.protocols, isEmpty);
    expect(summary.locations, isEmpty);
  });

  test('protected time is split at midnight', () {
    final history = const InsightsHistory().addProtected(
      DateTime(2026, 12, 16, 23),
      DateTime(2026, 12, 17, 1),
      method: 'XRAY',
      exit: 'de',
    );
    final summary = InsightsSummary.from(history, now);
    expect(summary.daily[11], const Duration(hours: 1));
    expect(summary.daily[12], const Duration(hours: 1));
    expect(summary.protectedTotal, const Duration(hours: 2));
    expect(summary.protocols, [(name: 'XRAY', time: const Duration(hours: 2))]);
    expect(summary.locations, [(name: 'de', time: const Duration(hours: 2))]);
  });

  test('top lists rank by time; past five, the rest sum up as other', () {
    var history = const InsightsHistory();
    for (final (method, minutes) in [
      ('XRAY', 50),
      ('GOOL', 40),
      ('OUTLINE', 30),
      ('PSIPHON', 20),
      ('WARP', 10),
      ('DNSTT', 5),
    ]) {
      history = protect(history, minutes, method: method, daysAgo: 1);
    }
    history = protect(history, 25, exit: 'nl');
    final summary = InsightsSummary.from(history, now);
    expect(summary.protocols.map((s) => s.name), [
      'XRAY',
      'GOOL',
      'OUTLINE',
      'PSIPHON',
      null,
    ]);
    expect(summary.protocols.last.time, const Duration(minutes: 15));
    // Time without a known method counts only in the day's total.
    expect(summary.locations, [
      (name: 'nl', time: const Duration(minutes: 25)),
    ]);
    expect(summary.protectedTotal, const Duration(minutes: 180));
  });

  test('all Premium plans are one protocol, whatever follows their name; so '
      'are names that differ only in case or spaces', () {
    var history = const InsightsHistory();
    for (final (method, minutes) in [
      ('PREMIUM 1M DE', 20),
      ('PREMIUM 30 SOS', 15),
      ('Premium', 10),
      ('XRAY', 30),
      ('Xray ', 5),
      ('PREMIUMISH', 1),
    ]) {
      history = protect(history, minutes, method: method);
    }
    expect(InsightsSummary.from(history, now).protocols, [
      (name: 'PREMIUM', time: const Duration(minutes: 45)),
      (name: 'XRAY', time: const Duration(minutes: 35)),
      (name: 'PREMIUMISH', time: const Duration(minutes: 1)),
    ]);
  });

  test('pruning keeps two weeks', () {
    final history = protect(
      protect(const InsightsHistory(), 30, daysAgo: 14),
      30,
      daysAgo: 13,
    ).pruned(now);
    expect(history.days.map((d) => d.day), ['2026-12-05']);
  });

  test('the history survives JSON; holds no times of day', () {
    final history = const InsightsHistory().addProtected(
      DateTime(2026, 12, 18, 9, 41),
      DateTime(2026, 12, 18, 10),
      method: 'XRAY',
      exit: 'de',
    );
    final json = jsonEncode(history.toJson());
    expect(json, isNot(contains('09:41')));
    expect(json, isNot(contains('T09')));
    final back = InsightsSummary.from(
      InsightsHistory.fromJson(jsonDecode(json)),
      now,
    );
    expect(back.protectedTotal, const Duration(minutes: 19));
    expect(back.locations.single.name, 'de');
    expect(InsightsHistory.fromJson('nope').days, isEmpty);
  });

  test('a first-version history keeps its daily totals', () {
    final old = {
      'v': 1,
      'days': [
        {
          'd': '2026-12-17',
          'p': 600,
          'a': 2,
          's': 1,
          'c': 4,
          'm': {
            'XRAY': [2, 1],
          },
        },
        'junk',
      ],
      'speeds': [
        {'d': '2026-12-17', 'down': 2.5, 'up': 1.0, 'ping': 90},
      ],
    };
    final summary = InsightsSummary.from(InsightsHistory.fromJson(old), now);
    expect(summary.daily[12], const Duration(minutes: 10));
    expect(summary.protocols, isEmpty);
  });
}
