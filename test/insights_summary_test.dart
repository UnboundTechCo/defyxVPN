import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:flutter_test/flutter_test.dart';

UsageSession _session(
  DateTime start,
  Duration duration, {
  String protocol = 'XRAY',
  String location = 'de',
}) => UsageSession(
  start: start,
  duration: duration,
  protocol: protocol,
  location: location,
);

void main() {
  final now = DateTime(2026, 12, 18, 15);

  test('14 days ending today, oldest first', () {
    final summary = InsightsSummary.from(const [], now);
    expect(summary.days, hasLength(14));
    expect(summary.days.first, DateTime(2026, 12, 5));
    expect(summary.days.last, DateTime(2026, 12, 18));
    expect(summary.isEmpty, isTrue);
    expect(summary.topProtocols, isEmpty);
  });

  test('a session over midnight is split between both days', () {
    final summary = InsightsSummary.from([
      _session(DateTime(2026, 12, 16, 23), const Duration(hours: 2)),
    ], now);
    expect(summary.daily[11], const Duration(hours: 1));
    expect(summary.daily[12], const Duration(hours: 1));
  });

  test('sessions older than 14 days are left out', () {
    final summary = InsightsSummary.from([
      _session(DateTime(2026, 11, 1), const Duration(hours: 5)),
    ], now);
    expect(summary.isEmpty, isTrue);
    expect(summary.topLocations, isEmpty);
  });

  test('top lists keep four names by time, then the rest as other', () {
    final sessions = [
      for (final (p, h) in [
        ('XRAY', 5),
        ('WARP', 4),
        ('PSIPHON', 3),
        ('OUTLINE', 2),
        ('DNSTT', 1),
      ])
        _session(DateTime(2026, 12, 18, 1), Duration(hours: h), protocol: p),
      _session(
        DateTime(2026, 12, 18, 9),
        const Duration(hours: 1),
        protocol: '',
      ),
    ];
    final top = InsightsSummary.from(sessions, now).topProtocols;
    expect(top.map((e) => e.name), [
      'XRAY',
      'WARP',
      'PSIPHON',
      'OUTLINE',
      InsightsSummary.other,
    ]);
    expect(top.first.share, closeTo(5 / 16, 1e-9));
    expect(top.last.share, closeTo(2 / 16, 1e-9));
  });

  test('a session survives its JSON; a broken entry reads as null', () {
    final session = _session(
      DateTime(2026, 12, 18, 1),
      const Duration(minutes: 7),
    );
    final back = UsageSession.fromJson(session.toJson())!;
    expect(back.start, session.start);
    expect(back.duration, session.duration);
    expect(back.protocol, 'XRAY');
    expect(back.location, 'de');
    expect(UsageSession.fromJson({'s': 'x'}), isNull);
    expect(UsageSession.fromJson('nope'), isNull);
  });
}
