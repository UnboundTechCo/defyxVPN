import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TelemetryConsent.discardOnLoad', () {
    test('deletes stored reports while the user has declined', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: true, granted: false),
        isTrue,
      );
    });

    test('keeps them after an agreement', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: true, granted: true),
        isFalse,
      );
    });

    test('keeps them until the user answers', () {
      expect(
        TelemetryConsent.discardOnLoad(decided: false, granted: false),
        isFalse,
      );
    });
  });
}
