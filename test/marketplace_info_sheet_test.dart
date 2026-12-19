import 'dart:async';

import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_info_sheet.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/subscription_usage_ring.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/marketplace_fakes.dart';
import 'helpers/marketplace_sheet_harness.dart';

const _label = marketplaceLabel;
const _usageJson = marketplaceUsageJson;
typedef _FakeMarketplaceInfoService = FakeMarketplaceInfoService;

void main() {
  group('MarketplaceInfoSheet', () {
    late _FakeMarketplaceInfoService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
            const EventChannel('com.defyx.vpn_events'),
            MockStreamHandler.inline(onListen: (_, _) {}),
          );
    });

    Future<ProviderContainer> pumpSettingsRow(WidgetTester tester) {
      service = _FakeMarketplaceInfoService();
      return pumpMarketplaceRow(tester, service);
    }

    const openSheet = openMarketplaceSheet;
    const pumpFrames = pumpSheetFrames;

    testWidgets('premium row opens the sheet and shows shimmer then usage', (
      tester,
    ) async {
      await pumpSettingsRow(tester);
      expect(find.byType(MarketplaceInfoSheet), findsNothing);

      await openSheet(tester);

      expect(find.byType(MarketplaceInfoSheet), findsOneWidget);
      expect(find.text(_label), findsOneWidget);
      expect(
        find.text(
          'This premium subscription was purchased directly from Defyx.',
        ),
        findsOneWidget,
      );
      expect(find.byType(SubscriptionUsageRingShimmer), findsNWidgets(2));
      expect(find.byType(SubscriptionUsageRing), findsNothing);
      expect(service.usageLabels, [_label]);

      service.usage.complete(SubscriptionUsageResponse.fromJson(_usageJson));
      await pumpFrames(tester);

      expect(find.byType(SubscriptionUsageRingShimmer), findsNothing);
      expect(find.byType(SubscriptionUsageRing), findsNWidgets(2));
      expect(find.text('99/300 GB', findRichText: true), findsOneWidget);
      expect(find.text('3/60 Days', findRichText: true), findsOneWidget);
      expect(find.text('REMAINING DATA'), findsOneWidget);
      expect(find.text('REMAINING TIME'), findsOneWidget);
      expect(
        find.text('Switch server without changing location.'),
        findsOneWidget,
      );
      expect(find.text('JUMP'), findsOneWidget);

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.byType(MarketplaceInfoSheet), findsNothing);
    });

    testWidgets('usage error shows a warning and retry reloads with shimmer', (
      tester,
    ) async {
      await pumpSettingsRow(tester);
      await openSheet(tester);

      service.usage.completeError(Exception('Connection error.'));
      await pumpFrames(tester);

      expect(
        find.text(
          'Could not load your usage. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('--/ GB', findRichText: true), findsOneWidget);

      service.usage = Completer();
      await tester.tap(find.text('RETRY'));
      await tester.pump();

      expect(find.byType(SubscriptionUsageRingShimmer), findsNWidgets(2));
      expect(service.usageLabels, [_label, _label]);

      service.usage.complete(SubscriptionUsageResponse.fromJson(_usageJson));
      await pumpFrames(tester);

      expect(find.text('99/300 GB', findRichText: true), findsOneWidget);
      expect(find.text('RETRY'), findsNothing);
    });
  });
}
