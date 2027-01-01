import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/language_menu_option.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every language has its own label', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final labels = {
      for (final language in AppLanguage.values) languageLabel(l10n, language),
    };
    expect(labels, hasLength(AppLanguage.values.length));
    expect(languageLabel(l10n, AppLanguage.english), l10n.english);
    expect(languageLabel(l10n, AppLanguage.persian), l10n.persian);
  });
}
