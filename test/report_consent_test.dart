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

    test('passes anything else as it is', () {
      const whole = '{"flowLine":[]}';
      expect(withReportConsent(whole, granted: true), whole);
      expect(withReportConsent('', granted: true), '');
    });
  });
}
