import 'dart:io';

import 'package:defyx_vpn/features/settings/domain/country_names.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryNames', () {
    test('reads ISO codes, the backend\'s plan countries and common names', () {
      expect(CountryNames.of('DE', 'en'), 'Germany');
      expect(CountryNames.of('germany', 'en'), 'Germany');
      expect(CountryNames.of('south_korea', 'en'), 'South Korea');
      expect(CountryNames.of('United States', 'en'), 'United States');
      expect(CountryNames.of('usa', 'en'), 'United States');
      expect(CountryNames.of(' uk ', 'en'), 'United Kingdom');
      expect(CountryNames.of('Holland', 'en'), 'Netherlands');
    });

    test('names them in the app\'s language', () {
      expect(CountryNames.of('NL', 'fa'), 'هلند');
      expect(CountryNames.of('NL', 'ru'), 'Нидерланды');
      expect(CountryNames.of('NL', 'zh'), '荷兰');
      // A language without names falls back to English.
      expect(CountryNames.of('NL', 'de'), 'Netherlands');
    });

    test('knows every country the app has a flag for', () {
      const flags = [
        'at',
        'au',
        'az',
        'be',
        'ca',
        'ch',
        'cz',
        'de',
        'dk',
        'ee',
        'es',
        'fi',
        'fr',
        'gb',
        'hr',
        'hu',
        'in',
        'ir',
        'it',
        'jp',
        'lv',
        'nl',
        'no',
        'pl',
        'pt',
        'ro',
        'rs',
        'ru',
        'se',
        'sg',
        'sk',
        'tr',
        'us',
      ];
      for (final code in flags) {
        for (final language in ['en', 'fa', 'ru', 'zh']) {
          expect(CountryNames.of(code, language), isNotNull, reason: code);
        }
      }
    });

    test('finds each location\'s flag, or the unknown-country flag', () {
      expect(CountryNames.flagAsset('DE'), 'assets/flags/de.svg');
      expect(CountryNames.flagAsset('united_states'), 'assets/flags/us.svg');
      expect(CountryNames.flagAsset('uk'), 'assets/flags/gb.svg');
      // A known country without a flag image, and a city.
      expect(CountryNames.flagAsset('uae'), 'assets/flags/xx.svg');
      expect(CountryNames.flagAsset('Frankfurt'), 'assets/flags/xx.svg');
    });

    test('lists exactly the flags in assets/flags', () {
      final files = {
        for (final file in Directory('assets/flags').listSync())
          file.uri.pathSegments.last.replaceAll('.svg', ''),
      }..remove('xx');
      expect(CountryNames.flagCodes, files);
    });

    test('leaves other locations alone', () {
      expect(CountryNames.of('Frankfurt', 'en'), isNull);
      expect(CountryNames.of('', 'en'), isNull);
    });
  });
}
