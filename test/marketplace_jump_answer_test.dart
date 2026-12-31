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

const _noServer =
    "There's no other server in this country right now. "
    'Try another country or method.';
const _explanation = 'Switch server without changing location.';

SubscriptionUsageResponse _usage({bool? canJump}) =>
    SubscriptionUsageResponse.fromJson({
      ...marketplaceUsageJson,
      'can_jump': ?canJump,
    });

void main() {
  group('The backend says whether a jump finds a server', () {
    late FakeMarketplaceInfoService service;
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
            const EventChannel('com.defyx.vpn_events'),
            MockStreamHandler.inline(onListen: (_, _) {}),
          );
    });

    Future<void> openSheet(
      WidgetTester tester, {
      bool connected = false,
    }) async {
      service = FakeMarketplaceInfoService();
      container = await pumpMarketplaceRow(tester, service);
      if (connected) {
        container.read(connectionStateProvider.notifier).setConnected();
      }
      await openMarketplaceSheet(tester);
    }

    void expectNothingWasCut() {
      expect(find.text('VPN will be disconnected'), findsNothing);
      expect(service.jumpLabels, isEmpty);
      expect(
        container.read(connectionStateProvider).status,
        ConnectionStatus.connected,
      );
    }

    testWidgets('none: the card says so and the button is off', (tester) async {
      await openSheet(tester, connected: true);
      expect(find.text(_explanation), findsOneWidget);

      service.usage.complete(_usage(canJump: false));
      await pumpSheetFrames(tester);

      expect(find.text(_noServer), findsOneWidget);
      expect(find.text(_explanation), findsNothing);
      final button = tester.widget<TextButton>(
        find.ancestor(of: find.text('JUMP'), matching: find.byType(TextButton)),
      );
      expect(button.enabled, isFalse);

      await tester.tap(find.text('JUMP'));
      await pumpSheetFrames(tester);
      expectNothingWasCut();
    });

    testWidgets('a tap before the answer waits for it and cuts nothing', (
      tester,
    ) async {
      await openSheet(tester, connected: true);

      await tester.tap(find.text('JUMP'));
      await pumpSheetFrames(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expectNothingWasCut();

      service.usage.complete(_usage(canJump: false));
      await pumpSheetFrames(tester);

      // On the card, and as the answer to the tap.
      expect(find.text(_noServer), findsNWidgets(2));
      expectNothingWasCut();
      await settleSheetToasts(tester);
    });

    testWidgets('the sheet can be closed while the app asks', (tester) async {
      await openSheet(tester, connected: true);
      await tester.tap(find.text('JUMP'));
      await tester.pump();

      await tester.tap(find.text('Got it'));
      await pumpSheetFrames(tester);
      expect(find.byType(MarketplaceInfoSheet), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      expectNothingWasCut();
    });

    testWidgets('no answer in time: the jump goes ahead', (tester) async {
      await openSheet(tester);

      await tester.tap(find.text('JUMP'));
      await tester.pump(const Duration(seconds: 4));
      expect(service.jumpLabels, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(service.jumpLabels, [marketplaceLabel]);

      service.jump.complete();
      await pumpSheetFrames(tester);
      await settleSheetToasts(tester);
    });

    for (final canJump in [true, null]) {
      testWidgets('$canJump: the jump goes ahead', (tester) async {
        await openSheet(tester);
        service.usage.complete(_usage(canJump: canJump));
        await pumpSheetFrames(tester);
        expect(find.text(_explanation), findsOneWidget);

        await tester.tap(find.text('JUMP'));
        await tester.pump();
        expect(service.jumpLabels, [marketplaceLabel]);

        service.jump.complete();
        await pumpSheetFrames(tester);
        await settleSheetToasts(tester);
      });
    }

    testWidgets('an error on the way: the jump goes ahead', (tester) async {
      await openSheet(tester);
      service.usage.completeError(Exception('Connection error.'));
      await pumpSheetFrames(tester);

      await tester.tap(find.text('JUMP'));
      await tester.pump();
      expect(service.jumpLabels, [marketplaceLabel]);

      service.jump.complete();
      await pumpSheetFrames(tester);
      await settleSheetToasts(tester);
    });
  });
}
