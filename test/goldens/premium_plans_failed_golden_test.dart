// Golden: the list of plans when it doesn't load, in English and in Persian.
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/premium_tab_provider.dart';
import 'package:defyx_vpn/features/premium/application/selected_plan_provider.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/presentation/screens/premium_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_fonts.dart';
import '../helpers/premium_landing_harness.dart';
import 'golden_harness.dart';

void main() {
  for (final language in ['en', 'fa']) {
    testWidgets('plans that did not load $language', (tester) async {
      await loadAppFonts();
      useAppFontFor(language);
      await pumpGolden(
        tester,
        const PremiumScreen(),
        device: GoldenDevice.phone,
        insets: const EdgeInsets.only(top: 54, bottom: 34),
        locale: Locale(language),
        overrides: [
          authProvider.overrideWith(() => FakeAuth(true)),
          premiumTabProvider.overrideWith((ref) => PremiumTab.plans),
          plansProvider.overrideWith(
            (ref) async => throw const ApiException('No answer'),
          ),
        ],
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PremiumScreen),
        matchesGoldenFile(
          goldenFile('premium_plans_failed_$language', GoldenDevice.phone),
        ),
      );
    }, skip: goldenSkip != false);
  }
}
