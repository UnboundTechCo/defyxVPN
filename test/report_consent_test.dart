import 'dart:convert';

import 'package:defyx_vpn/features/vpn/application/report_consent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('withReportConsent', () {
    const methods = '[{"label":"xray","steps":[{"key":"a"}]}]';

    test('wraps the methods with the consent', () {
      final wrapped = jsonDecode(withReportConsent(methods, granted: true));
      expect(wrapped['methods'], jsonDecode(methods));
      expect(wrapped['reports'], isTrue);

      final refused = jsonDecode(withReportConsent(methods, granted: false));
      expect(refused['reports'], isFalse);
    });

    test('adds the link and power saving only when known and on', () {
      final plain = jsonDecode(withReportConsent(methods, granted: false));
      expect(plain.containsKey('link'), isFalse);
      expect(plain.containsKey('powerSaving'), isFalse);

      final device = jsonDecode(
        withReportConsent(
          methods,
          granted: true,
          link: 'cellular',
          powerSaving: true,
        ),
      );
      expect(device['methods'], jsonDecode(methods));
      expect(device['link'], 'cellular');
      expect(device['powerSaving'], isTrue);
    });

    test('asks for the quality checks only when the user wants them', () {
      final off = jsonDecode(withReportConsent(methods, granted: true));
      expect(off.containsKey('qualityChecks'), isFalse);

      final on = jsonDecode(
        withReportConsent(methods, granted: true, qualityChecks: true),
      );
      expect(on['methods'], jsonDecode(methods));
      expect(on['qualityChecks'], isTrue);
    });

    test('passes anything else as it is', () {
      const whole = '{"flowLine":[]}';
      expect(withReportConsent(whole, granted: true), whole);
      expect(withReportConsent('', granted: true), '');
    });
  });
}
