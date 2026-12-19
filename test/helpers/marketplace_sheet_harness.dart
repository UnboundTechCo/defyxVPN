import 'dart:async';

import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item/settings_item_title.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/features/premium/application/marketplace_info_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'marketplace_fakes.dart';

class FakeMarketplaceInfoService implements MarketplaceInfoService {
  Completer<SubscriptionUsageResponse> usage = Completer();
  Completer<void> jump = Completer();
  final List<String> usageLabels = [];
  final List<String> jumpLabels = [];

  @override
  Future<SubscriptionUsageResponse> getUsage(String label) {
    usageLabels.add(label);
    return usage.future;
  }

  @override
  Future<void> jumpServer(String label) {
    jumpLabels.add(label);
    return jump.future;
  }
}

const marketplacePremiumItem = SettingsItem(
  id: 'premium',
  title: marketplaceLabel,
  isEnabled: true,
  isAccessible: true,
  description: 'Defyx Premium Service',
  isPremium: true,
);

/// Pumps the settings row of [marketplacePremiumItem] over [service].

Future<ProviderContainer> pumpMarketplaceRow(
  WidgetTester tester,
  FakeMarketplaceInfoService service,
) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [marketplaceInfoServiceProvider.overrideWithValue(service)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (context, child) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SettingsItemWidget(item: marketplacePremiumItem),
            ),
          ),
        ),
      ),
    ),
  );
  return container;
}

Future<void> openMarketplaceSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(SettingsItemTitle.premiumBadgeKey));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> pumpSheetFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 6; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> settleSheetToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pump(const Duration(seconds: 1));
}
