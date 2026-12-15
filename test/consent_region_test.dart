import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool decide(String? zone, [List<String?> countries = const []]) =>
      ConsentRegion.decide(zone: zone, countries: countries);

  test('asks in the EU, the EEA, the UK and Switzerland', () {
    for (final zone in [
      'Europe/Berlin',
      'Europe/Paris',
      'Europe/Dublin',
      'Atlantic/Canary',
      'Asia/Nicosia',
      'Indian/Reunion',
      'Atlantic/Reykjavik',
      'Europe/Oslo',
      'Europe/London',
      'Europe/Zurich',
    ]) {
      expect(decide(zone), isTrue, reason: zone);
    }
  });

  test('does not ask elsewhere, Europe included', () {
    for (final zone in [
      'Asia/Tehran',
      'Europe/Moscow',
      'Europe/Istanbul',
      'Europe/Kyiv',
      'Europe/Minsk',
      'Asia/Shanghai',
      'America/New_York',
      'Asia/Dubai',
    ]) {
      expect(decide(zone), isFalse, reason: zone);
    }
  });

  test('a known time zone outweighs the locale', () {
    // Persian on a phone in Germany; English (UK) on a phone in Iran.
    expect(decide('Europe/Berlin', ['IR']), isTrue);
    expect(decide('Asia/Tehran', ['GB']), isFalse);
  });

  test('without a usable time zone, any of the locales decides', () {
    expect(decide(null, ['US', 'DE']), isTrue);
    expect(decide('Etc/Unknown', ['FR']), isTrue);
    expect(decide('Etc/UTC', ['IR', null]), isFalse);
    expect(decide(null), isFalse);
  });
}
