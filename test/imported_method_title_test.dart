// The badge of a premium method from an imported file: its usage and server
// jump need the account that bought it, so it says what the method is.
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_info_sheet.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_title.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

SettingsItem _premium({String? description}) => SettingsItem(
  id: 'Gold DE',
  title: 'Gold DE',
  isEnabled: true,
  isAccessible: true,
  kind: 'premium',
  planId: 'g',
  description: description,
  isImported: true,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  for (final (description, message) in [
    ('Fast servers', 'Fast servers'),
    (null, l10n.importedConfigsNotice),
  ]) {
    testWidgets('description $description: says "$message"', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: ToastificationWrapper(
            config: ToastUtil.config,
            child: ScreenUtilInit(
              designSize: const Size(393, 852),
              builder: (_, _) => MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: SettingsItemTitle(
                    item: _premium(description: description),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(SettingsItemTitle.premiumBadgeKey));
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(find.text(message), findsOneWidget);
      expect(find.byType(MarketplaceInfoSheet), findsNothing);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('no info icon beside it inside a plan', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SettingsItemTitle(item: _premium(), compact: true),
          ),
        ),
      ),
    );
    expect(find.byType(InkWell), findsNothing);
  });
}
