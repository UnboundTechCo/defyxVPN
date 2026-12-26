import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_social_row.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/social_icon_button.dart';
import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale: the quick menu opens the right channel', (
      tester,
    ) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: QuickMenuSocialRow()),
          ),
        ),
      );
      final telegram = tester
          .widgetList<SocialIconButton>(find.byType(SocialIconButton))
          .singleWhere((icon) => icon.iconPath == AppIconPaths.telegramPath);
      expect(
        telegram.url,
        locale.languageCode == 'fa'
            ? 'https://t.me/defyxvpn_fa'
            : 'https://t.me/defyxvpn',
      );
    });
  }
}
