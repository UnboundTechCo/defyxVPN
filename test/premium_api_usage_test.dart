import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/marketplace_fakes.dart';

const _link = marketplaceLink;
typedef _FakePremiumServer = FakePremiumServer;

void main() {
  group('PremiumApiService', () {
    late _FakePremiumServer server;
    late PremiumApiService api;

    setUp(() async {
      server = _FakePremiumServer();
      await server.start();
      api = PremiumApiService(baseUrl: server.baseUrl, token: 'test-token');
    });

    tearDown(() => server.close());

    test('gets the usage with the encoded subscription link', () async {
      final usage = await api.getSubscriptionUsage(_link);

      expect(
        server.requests.single,
        startsWith('GET /subscription/usage-link/'),
      );
      expect(
        server.requests.single,
        contains('https%3A%2F%2Fpanel.example.com'),
      );
      expect(server.usageLinks.single, _link);
      expect(server.authorizations.single, 'Bearer test-token');
      expect(usage.remainingVolumeGb, 99);
      expect(usage.remainingDays, 3);
    });

    test('gets the usage of a plan by its subscription id', () async {
      final usage = await api.getPlanUsage(42);

      expect(server.requests.single, 'GET /subscription/42/usage');
      expect(server.authorizations.single, 'Bearer test-token');
      expect(usage.totalVolumeGb, 300);
      expect(usage.devices, 5);
    });

    test('reports the server message when the usage is not found', () async {
      server.failStatus = 404;
      server.failBody = {
        'message': 'Subscription not found',
        'statusCode': 404,
      };

      await expectLater(
        api.getSubscriptionUsage(_link),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Subscription not found'),
          ),
        ),
      );
    });

    test('reports an expired token for the usage request', () async {
      server.failStatus = 401;

      await expectLater(
        api.getSubscriptionUsage(_link),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Token expired'),
          ),
        ),
      );
    });

    test('patches transfer-server with the subscription link', () async {
      await api.transferServer(_link);

      expect(server.requests.single, 'PATCH /subscription/transfer-server');
      expect(server.transferBodies.single, {'link': _link});
      expect(server.authorizations.single, 'Bearer test-token');
    });

    test('reports the server message when no other server exists', () async {
      server.failStatus = 404;
      server.failBody = {
        'message': 'No alternative config storage found for the same country',
        'statusCode': 404,
      };

      await expectLater(
        api.transferServer(_link),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('No alternative config storage found'),
          ),
        ),
      );
    });

    test('falls back to a generic message for non JSON errors', () async {
      server.failStatus = 404;
      server.failBody = 'gateway';

      await expectLater(
        api.transferServer(_link),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Resource not found'),
          ),
        ),
      );
    });

    test('reports a connection error when the server is unreachable', () async {
      await server.close();

      await expectLater(api.transferServer(_link), throwsException);
      await expectLater(api.getSubscriptionUsage(_link), throwsException);
    });
  });
}
