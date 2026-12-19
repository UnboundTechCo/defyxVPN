import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Whether the device is somewhere that needs consent before usage
/// statistics are collected: the EU, the rest of the EEA, the UK and
/// Switzerland (GDPR and ePrivacy, and their UK and Swiss counterparts).
/// There, sharing starts off and the privacy notice asks (TelemetryConsent).
///
/// Decided on the device, from its time zone, which phones set from the
/// mobile network. The IP address is no use here: through the VPN it's the
/// exit's. When the time zone is unknown or plain UTC, the device's locales
/// decide. Small states inside the area count as in it.
class ConsentRegion {
  ConsentRegion._();

  static bool _requiresOptIn = false;

  static bool get requiresOptIn => _requiresOptIn;

  @visibleForTesting
  static set requiresOptIn(bool value) => _requiresOptIn = value;

  /// Once in main(), before TelemetryConsent.load.
  static Future<void> detect() async {
    String? zone;
    try {
      zone = (await FlutterTimezone.getLocalTimezone().timeout(
        const Duration(seconds: 2),
      )).identifier;
    } catch (e) {
      AppLog.error('Time zone unknown: $e');
    }
    _requiresOptIn = decide(
      zone: zone,
      countries: PlatformDispatcher.instance.locales.map((l) => l.countryCode),
    );
  }

  @visibleForTesting
  static bool decide({String? zone, required Iterable<String?> countries}) {
    if (zone != null && !_unknownZones.contains(zone)) {
      return _zones.contains(zone);
    }
    return countries.any((c) => c != null && _countries.contains(c));
  }

  static const _unknownZones = {
    '',
    'Etc/Unknown',
    'UTC',
    'Etc/UTC',
    'Etc/UCT',
    'UCT',
    'Universal',
    'Zulu',
    'Etc/Universal',
    'Etc/Zulu',
    'GMT',
    'Etc/GMT',
    'Etc/GMT0',
    'Etc/GMT+0',
    'Etc/GMT-0',
    'Etc/Greenwich',
    'Greenwich',
  };

  static const _zones = {
    // EU
    'Europe/Vienna',
    'Europe/Brussels',
    'Europe/Sofia',
    'Europe/Zagreb',
    'Asia/Nicosia',
    'Asia/Famagusta',
    'Europe/Nicosia',
    'Europe/Prague',
    'Europe/Copenhagen',
    'Europe/Tallinn',
    'Europe/Helsinki',
    'Europe/Mariehamn',
    'Europe/Paris',
    'America/Guadeloupe',
    'America/Martinique',
    'America/Cayenne',
    'America/Marigot',
    'Indian/Reunion',
    'Indian/Mayotte',
    'Europe/Berlin',
    'Europe/Busingen',
    'Europe/Athens',
    'Europe/Budapest',
    'Europe/Dublin',
    'Eire',
    'Europe/Rome',
    'Europe/Riga',
    'Europe/Vilnius',
    'Europe/Luxembourg',
    'Europe/Malta',
    'Europe/Amsterdam',
    'Europe/Warsaw',
    'Poland',
    'Europe/Lisbon',
    'Atlantic/Madeira',
    'Atlantic/Azores',
    'Portugal',
    'Europe/Bucharest',
    'Europe/Bratislava',
    'Europe/Ljubljana',
    'Europe/Madrid',
    'Africa/Ceuta',
    'Atlantic/Canary',
    'Europe/Stockholm',
    // Rest of the EEA
    'Atlantic/Reykjavik',
    'Iceland',
    'Europe/Vaduz',
    'Europe/Oslo',
    'Arctic/Longyearbyen',
    'Atlantic/Jan_Mayen',
    // UK, its Crown Dependencies and Gibraltar
    'Europe/London',
    'Europe/Belfast',
    'GB',
    'GB-Eire',
    'Europe/Jersey',
    'Europe/Guernsey',
    'Europe/Isle_of_Man',
    'Europe/Gibraltar',
    // Switzerland, and the small states inside the area
    'Europe/Zurich',
    'Europe/Monaco',
    'Europe/San_Marino',
    'Europe/Vatican',
    'Europe/Andorra',
  };

  static const _countries = {
    // EU, with France's and Finland's regions that have their own codes
    'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'AX', 'FR', 'GF',
    'GP', 'MQ', 'MF', 'RE', 'YT', 'DE', 'GR', 'HU', 'IE', 'IT', 'LV', 'LT',
    'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', 'SI', 'ES', 'SE',
    // Rest of the EEA
    'IS', 'LI', 'NO', 'SJ',
    // UK and the rest
    'GB', 'JE', 'GG', 'IM', 'GI', 'CH', 'MC', 'SM', 'VA', 'AD',
  };
}
