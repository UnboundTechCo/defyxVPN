// The marketplace pages: one header with the landing page, and one spinner
// at a time.
import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/application/premium_wallet_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/wallet_screen.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_landing_parts.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_plans_options.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/premium_landing_harness.dart';
import 'helpers/premium_page_harness.dart';

void main() {
  AppButton button(WidgetTester tester, String label) =>
      tester.widget<AppButton>(
        find.byWidgetPredicate((w) => w is AppButton && w.label == label),
      );

  for (final language in ['en', 'fa']) {
    testWidgets('the title and its crown stay put between the two Premium '
        'pages, $language', (tester) async {
      Finder crown() => find.descendant(
        of: find.byType(PremiumHeading),
        matching: find.byType(PositionedDirectional),
      );
      await loadAppFonts();
      useAppFontFor(language);
      await pumpPremium(
        tester,
        premiumRouter(DefyxVPNRoutes.premium.route),
        loggedIn: false,
        locale: Locale(language),
      );
      final title = tester.getRect(find.byType(PremiumHeading));
      final landingCrown = tester.getRect(crown());

      await pumpPremiumPage(
        tester,
        const PremiumScreen(),
        locale: Locale(language),
        overrides: [
          balanceProvider.overrideWith((ref) => Completer<double>().future),
          plansProvider.overrideWith((ref) async => []),
        ],
      );
      expect(tester.getRect(find.byType(PremiumHeading)), title);
      expect(tester.getRect(crown()), landingCrown);
      // Over the first letter: «پ» is at the right.
      language == 'fa'
          ? expect(landingCrown.center.dx, greaterThan(title.center.dx))
          : expect(landingCrown.center.dx, lessThan(title.center.dx));
    });
  }

  testWidgets('the wallet spins only at the balance while it loads', (
    tester,
  ) async {
    await pumpPremiumPage(
      tester,
      const WalletScreen(),
      overrides: [
        balanceProvider.overrideWith((ref) => Completer<double>().future),
      ],
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(button(tester, 'Top up').isDisabled, isTrue);
    expect(button(tester, 'Top up').isLoading, isFalse);
  });

  testWidgets('the plans spin only in their list while they load', (
    tester,
  ) async {
    await pumpPremiumPage(
      tester,
      Scaffold(body: PremiumPlanSelect(navigateToDetails: () {})),
      overrides: [
        plansProvider.overrideWith(
          (ref) => Completer<List<PlansResponse>>().future,
        ),
      ],
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(button(tester, 'Choose').isDisabled, isTrue);
    expect(button(tester, 'Choose').isLoading, isFalse);
  });

  testWidgets(
    'signing in with Apple spins its button and disables the rest',
    (tester) async {
      final asked = Completer<Object?>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.aboutyou.dart_packages.sign_in_with_apple'),
        (_) => asked.future,
      );
      await pumpPremiumPage(
        tester,
        Consumer(
          builder: (_, ref, _) =>
              PremiumLogin(ref: ref, navigateToLoginByCode: () {}),
        ),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PremiumLogin)),
      );
      await tester.tap(find.text(l10n.continueWithApple));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(button(tester, l10n.continueWithApple).isLoading, isTrue);
      for (final label in [l10n.login, l10n.easyLogin]) {
        expect(button(tester, label).isDisabled, isTrue);
        expect(button(tester, label).isLoading, isFalse);
      }
      // The login asks dart:io's Platform, which a test can't change: only an
      // Apple host shows the button.
    },
    skip: !(Platform.isMacOS || Platform.isIOS),
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );
}
