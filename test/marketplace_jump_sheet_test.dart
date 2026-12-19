import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/marketplace/marketplace_info_sheet.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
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
    const settleToasts = settleSheetToasts;

    testWidgets('jump runs directly when the VPN is off and reports success', (
      tester,
    ) async {
      await pumpSettingsRow(tester);
      await openSheet(tester);
      service.usage.complete(SubscriptionUsageResponse.fromJson(_usageJson));
      await pumpFrames(tester);

      await tester.tap(find.text('JUMP'));
      await tester.pump();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('VPN will be disconnected'), findsNothing);
      expect(service.jumpLabels, [_label]);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('JUMP'), findsNothing);

      service.jump.complete();
      await pumpFrames(tester);

      expect(find.text('JUMP'), findsOneWidget);
      expect(find.text('Server switched successfully.'), findsOneWidget);
      expect(service.usageLabels, [_label, _label]);
      await settleToasts(tester);
    });

    testWidgets('jump failure shows a warning with the reason', (tester) async {
      await pumpSettingsRow(tester);
      await openSheet(tester);
      service.usage.complete(SubscriptionUsageResponse.fromJson(_usageJson));
      await pumpFrames(tester);

      await tester.tap(find.text('JUMP'));
      await tester.pump();
      service.jump.completeError(Exception('No alternative server'));
      await pumpFrames(tester);

      expect(
        find.text('Could not switch server: No alternative server'),
        findsOneWidget,
      );
      expect(find.text('JUMP'), findsOneWidget);
      await settleToasts(tester);
    });

    testWidgets(
      'running VPN asks before jumping and cancel keeps it connected',
      (tester) async {
        final container = await pumpSettingsRow(tester);
        container.read(connectionStateProvider.notifier).setConnected();
        await openSheet(tester);
        service.usage.complete(SubscriptionUsageResponse.fromJson(_usageJson));
        await tester.pump();
        await tester.pump();

        await tester.tap(find.text('JUMP'));
        await tester.pumpAndSettle();

        expect(find.text('VPN will be disconnected'), findsOneWidget);
        expect(find.text('Yes, switch server'), findsOneWidget);
        expect(service.jumpLabels, isEmpty);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(find.text('VPN will be disconnected'), findsNothing);
        expect(service.jumpLabels, isEmpty);
        expect(
          container.read(connectionStateProvider).status,
          ConnectionStatus.connected,
        );
        expect(find.byType(MarketplaceInfoSheet), findsOneWidget);
      },
    );
  });
}
