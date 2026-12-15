import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/marketplace_info_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/marketplace_fakes.dart';

const _label = marketplaceLabel;
const _link = marketplaceLink;
const _jumpedLink = marketplaceJumpedLink;
const _flowLine = marketplaceFlowLine;
typedef _FakePremiumServer = FakePremiumServer;
typedef _FakeSecureStorage = FakeSecureStorage;
typedef _FakeFlowlineService = FakeMarketplaceFlowlineService;
typedef _FakePremiumApiNotifier = FakePremiumApiNotifier;

void main() {
  group('MarketplaceInfoService', () {
    late _FakePremiumServer server;
    late _FakeSecureStorage storage;
    late _FakeFlowlineService flowlineService;
    late ProviderContainer container;

    setUp(() async {
      server = _FakePremiumServer();
      await server.start();
      storage = _FakeSecureStorage()..values[flowLineKey] = _flowLine(_link);
      flowlineService = _FakeFlowlineService(storage);
      container = ProviderContainer(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
          flowlineServiceProvider.overrideWithValue(flowlineService),
          premiumApiServiceProvider.overrideWith(
            () => _FakePremiumApiNotifier(server.baseUrl),
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await server.close();
    });

    test('loads the usage with the link stored in the flowline', () async {
      final usage = await container.read(
        subscriptionUsageProvider(_label).future,
      );

      expect(server.usageLinks.single, _link);
      expect(usage.totalDays, 60);
    });

    test('fails without a request when the method has no link', () async {
      final service = container.read(marketplaceInfoServiceProvider);

      await expectLater(
        service.getUsage('Premium 1M SOS'),
        throwsA(isA<SubscriptionLinkNotFoundException>()),
      );
      await expectLater(
        service.jumpServer('Premium 1M SOS'),
        throwsA(isA<SubscriptionLinkNotFoundException>()),
      );
      expect(server.requests, isEmpty);
      expect(flowlineService.saves, isEmpty);
    });

    test(
      'jumps, updates the flowline and reloads usage with the new link',
      () async {
        final subscription = container.listen(
          subscriptionUsageProvider(_label),
          (_, _) {},
        );
        await container.read(subscriptionUsageProvider(_label).future);

        await container.read(marketplaceInfoServiceProvider).jumpServer(_label);
        container.invalidate(subscriptionUsageProvider(_label));
        await container.read(subscriptionUsageProvider(_label).future);
        subscription.close();

        expect(server.transferBodies.single, {'link': _link});
        expect(flowlineService.saves.single, (
          offlineMode: false,
          forceUpdate: true,
        ));
        expect(server.usageLinks, [_link, _jumpedLink]);
        expect(server.requests.map((request) => request.split(' ').first), [
          'GET',
          'PATCH',
          'GET',
        ]);
      },
    );

    test('does not update the flowline when the jump request fails', () async {
      server.failStatus = 404;
      server.failBody = {
        'message': 'No alternative config storage found for the same country',
      };

      await expectLater(
        container.read(marketplaceInfoServiceProvider).jumpServer(_label),
        throwsException,
      );
      expect(flowlineService.saves, isEmpty);
      expect(storage.values[flowLineKey], _flowLine(_link));
    });
  });
}
