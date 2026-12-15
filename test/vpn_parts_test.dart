import 'package:defyx_vpn/features/vpn/application/vpn_context.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_telemetry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('coreFirebaseEvent', () {
    test('takes the title out and stringifies the rest', () {
      final (title, data) = coreFirebaseEvent(
        '{"title":"scan","count":3,"ok":true}',
      );
      expect(title, 'scan');
      expect(data, {'count': '3', 'ok': 'true'});
    });

    test('defaults the title', () {
      final (title, data) = coreFirebaseEvent('{"a":null}');
      expect(title, 'Unknown');
      expect(data, {'a': 'null'});
    });
  });

  test('TokenExpiryDebounce lets one signal through per window', () {
    final debounce = TokenExpiryDebounce();
    final start = DateTime(2026);
    expect(debounce.shouldHandle(start), isTrue);
    expect(
      debounce.shouldHandle(start.add(const Duration(seconds: 5))),
      isFalse,
    );
    expect(
      debounce.shouldHandle(
        start.add(const Duration(seconds: 5, milliseconds: 1)),
      ),
      isTrue,
    );
    expect(
      debounce.shouldHandle(start.add(const Duration(seconds: 6))),
      isFalse,
    );
  });

  test('VpnContext counts seconds since the attempt started', () {
    final context = VpnContext();
    final now = DateTime(2026, 1, 1, 12);
    expect(context.secondsSinceStart(now), 0);
    context.connectionStartTime = now.subtract(const Duration(seconds: 42));
    expect(context.secondsSinceStart(now), 42);
  });
}
