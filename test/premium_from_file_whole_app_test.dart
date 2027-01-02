// Somebody without an account imports a Defyx file, in the whole app: the
// Premium card and the login then say that Premium works.
import 'dart:convert';

import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_premium_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/fake_file_picker.dart';
import 'helpers/flowline_rig.dart';
import 'helpers/whole_app.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a file makes Premium active without a sign-in', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final before = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = before);
    FilePickerPlatform.instance = FakeFilePicker()
      ..file = FakePickedFile(
        utf8.encode(flowlinePayload([premiumMethod, builtInMethod])),
      );

    final app = await WholeApp.open(
      tester,
      methods: [builtInMethod.cast<String, Object>()],
      signedIn: false,
    );
    await app.tap(find.text(l10n.gotIt));
    await app.openTab(AppScreen.settings);
    expect(find.text(l10n.loginOrRegister), findsOneWidget);

    await app.tap(find.text(l10n.synchronization.toUpperCase()));
    await app.tap(find.text(l10n.importConfig));
    await app.wait(const Duration(seconds: 10));
    expect(find.text(l10n.premiumActive), findsOneWidget);
    expect(find.text(l10n.loginOrRegister), findsNothing);

    await app.tap(find.byType(SettingsPremiumWidget));
    await app.tap(find.text(l10n.premiumTabAccount));
    expect(find.text(l10n.premiumFromFileNote), findsOneWidget);
    expect(find.text(l10n.login), findsOneWidget);
  });
}
