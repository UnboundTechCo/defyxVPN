import 'package:defyx_vpn/features/vpn/application/connect_attempt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late ConnectAttempt attempt;

  setUp(() {
    now = DateTime.utc(2026, 12, 13, 12);
    attempt = ConnectAttempt(now: () => now);
  });

  test('ends a pending attempt once, with its trigger and duration', () {
    attempt.start(ConnectAttempt.attempt);
    now = now.add(const Duration(seconds: 42));

    expect(attempt.end(), (trigger: 'attempt', seconds: 42));
    expect(attempt.isPending, isFalse);
    expect(attempt.end(), isNull);
  });

  test('has nothing to end before any attempt starts', () {
    expect(attempt.isPending, isFalse);
    expect(attempt.end(), isNull);
  });

  test('a new start replaces the trigger and the start time', () {
    attempt.start(ConnectAttempt.attempt);
    now = now.add(const Duration(seconds: 30));
    attempt.start(ConnectAttempt.nextConfig);
    now = now.add(const Duration(seconds: 5));

    expect(attempt.end(), (trigger: 'next_config', seconds: 5));
  });
}
