// Premium from an imported file works without a sign-in, and the app says so:
// on the Premium card in Preferences and above the login.
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login_by_code.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/cards/settings_premium_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/flowline_rig.dart';
import 'helpers/premium_page_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Premium is from a file', () {
    Future<bool> afterImport(
      Map<String, dynamic> method, {
      bool signedIn = false,
    }) async {
      final rig = await FlowlineRig.start(
        signedIn: signedIn,
        saved: [builtInMethod],
      );
      await rig.service.importFile(flowlinePayload([method]));
      return rig.container.read(premiumFromFileProvider);
    }

    test('signed out, once a Premium config is imported', () async {
      expect(await afterImport(premiumMethod), isTrue);
    });

    test('not with a Market config, which is no Premium', () async {
      expect(await afterImport(marketMethod), isFalse);
    });

    test('not when signed in: that is what the app shows then', () async {
      expect(await afterImport(premiumMethod, signedIn: true), isFalse);
    });

    test('not while the methods of an account are still listed', () async {
      final rig = await FlowlineRig.start(signedIn: true);
      await rig.fetch([premiumMethod, builtInMethod]);
      final auth = rig.container.read(authProvider.notifier);
      auth.state = AsyncData(AuthData(email: '', isLoggedIn: false));
      expect(rig.container.read(premiumStatusProvider), isTrue);
      expect(rig.container.read(premiumFromFileProvider), isFalse);
    });

    test('no longer once the configs are removed', () async {
      final rig = await FlowlineRig.start(saved: [builtInMethod]);
      await rig.service.importFile(flowlinePayload([premiumMethod]));
      await rig.service.removeImported();
      expect(rig.container.read(premiumFromFileProvider), isFalse);
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('the login says it is not needed ($locale)', (tester) async {
      final note = find.text(l10n.premiumFromFileNote);
      for (final page in [
        Consumer(
          builder: (_, ref, _) =>
              PremiumLogin(ref: ref, navigateToLoginByCode: () {}),
        ),
        PremiumLoginByCode(navigateToLogin: () {}),
      ]) {
        for (final fromFile in [true, false]) {
          await pumpPremiumPage(
            tester,
            KeyedSubtree(key: UniqueKey(), child: page),
            locale: locale,
            size: const Size(320, 568),
            overrides: [premiumFromFileProvider.overrideWithValue(fromFile)],
          );
          expect(note, fromFile ? findsOneWidget : findsNothing);
          expect(find.text(l10n.login), findsOneWidget);
        }
      }
    });
  }

  testWidgets('signed in, the card says so, as before', (tester) async {
    await pumpPremiumPage(
      tester,
      Scaffold(
        body: Consumer(builder: (_, ref, _) => SettingsPremiumWidget(ref: ref)),
      ),
      overrides: [premiumFromFileProvider.overrideWithValue(false)],
    );
    expect(find.text('LOGGED IN'), findsOneWidget);
    expect(find.text('PREMIUM ACTIVE'), findsNothing);
  });
}
