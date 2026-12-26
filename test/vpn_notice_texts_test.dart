// The texts of Android's VPN notification, passed on in the app's language.
import 'dart:io';

import 'package:defyx_vpn/app/shell/vpn_notice_texts.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Android falls back to its own English text for a key it isn't given.
  test('Android has the same keys, and the same English', () {
    final source = File(
      'android/app/src/main/kotlin/com/defyx/defyx/NoticeText.kt',
    ).readAsStringSync();
    final android = {
      for (final match in RegExp(
        r'^    [A-Z_]+\("(\w+)", "(.+)"\)[,;]$',
        multiLine: true,
      ).allMatches(source))
        match[1]!: match[2]!,
    };
    expect(VpnNoticeTexts.of(AppLocalizationsEn()), android);
  });

  test('every language keeps the place of the method', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final texts = VpnNoticeTexts.of(lookupAppLocalizations(locale));
      expect(texts['connected'], contains('{method}'), reason: '$locale');
      expect(texts.values, everyElement(isNotEmpty), reason: '$locale');
    }
  });
}
