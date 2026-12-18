/// The country of a time zone, for the "location is hidden" check. Read on
/// the device; no request leaves it. Zones not listed give null.
abstract final class HomeRegion {
  static String? ofTimeZone(String zone) => _zones[zone.toLowerCase()];

  static const Map<String, String> _zones = {
    'asia/tehran': 'ir',
    'asia/dubai': 'ae',
    'asia/baku': 'az',
    'asia/kolkata': 'in',
    'asia/calcutta': 'in',
    'asia/shanghai': 'cn',
    'asia/tokyo': 'jp',
    'asia/singapore': 'sg',
    'europe/istanbul': 'tr',
    'europe/moscow': 'ru',
    'europe/berlin': 'de',
    'europe/london': 'gb',
    'europe/paris': 'fr',
    'europe/amsterdam': 'nl',
    'europe/brussels': 'be',
    'europe/vienna': 'at',
    'europe/zurich': 'ch',
    'europe/stockholm': 'se',
    'europe/oslo': 'no',
    'europe/copenhagen': 'dk',
    'europe/helsinki': 'fi',
    'europe/madrid': 'es',
    'europe/rome': 'it',
    'europe/warsaw': 'pl',
    'europe/prague': 'cz',
    'europe/kyiv': 'ua',
    'europe/kiev': 'ua',
    'america/new_york': 'us',
    'america/chicago': 'us',
    'america/denver': 'us',
    'america/los_angeles': 'us',
    'america/phoenix': 'us',
    'america/toronto': 'ca',
    'america/vancouver': 'ca',
    'australia/sydney': 'au',
    'australia/melbourne': 'au',
  };
}
