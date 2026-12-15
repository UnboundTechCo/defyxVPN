// Characterization: BalancePurchaseService against a fake store and backend,
// through its public API. Pins loading, buying, verification and errors
// before balance_purchase_service.dart is split.
import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/purchase/balance_purchase_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/fake_purchase_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakePurchaseStore store;
  late FakePremiumApi api;
  late BalancePurchaseService service;
  late int refreshes;

  setUp(() async {
    PackageInfo.setMockInitialValues(
      appName: 'Defyx',
      packageName: 'p',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    );
    store = FakePurchaseStore()..install();
    store.products = [product('big', 9.99), product('small', 0.99)];
    api = FakePremiumApi();
    refreshes = 0;
    final container = ProviderContainer(
      overrides: [
        premiumApiServiceProvider.overrideWith(
          () => FakePremiumApiNotifier(api),
        ),
      ],
    );
    addTearDown(container.dispose);
    service = BalancePurchaseService(
      premiumApi: () => container.read(premiumApiServiceProvider.future),
      productIds: {'small', 'big', 'gone'},
      refreshBalance: () async => refreshes++,
      hasStore: true, // Faked: the host (Linux in CI) needs none.
    );
    addTearDown(service.dispose);
  });

  Future<void> settle() => pumpEventQueue();

  test('initialize loads products by price and the balance', () async {
    store.notFound = ['gone'];
    await service.initialize();
    expect(service.isStoreAvailable, isTrue);
    expect(service.isLoading, isFalse);
    expect(service.errorMessage, isNull);
    expect(service.products.map((p) => p.id), ['small', 'big']);
    expect(service.missingProductIds, {'gone'});
    expect(service.productById('big')!.rawPrice, 9.99);
    expect(service.productById('nope'), isNull);
    expect(refreshes, 0); // Only a Play recovery that credits refreshes it.
  });

  test('an unavailable store is an error, nothing is queried', () async {
    store.available = false;
    await service.initialize();
    expect(service.errorMessage, 'App Store or Google Play is unavailable');
    expect(store.calls, isEmpty);
    expect(() => service.purchase('small'), throwsA(isA<StateError>()));
  });

  test('a failed product query shows the store\'s message', () async {
    store.queryError = IAPError(source: 's', code: 'c', message: 'no products');
    await service.initialize();
    expect(service.errorMessage, 'no products');
  });

  test('buying: verified by the backend, balance set, completed', () async {
    await service.initialize();
    final bought = service.purchase('small');
    await settle();
    expect(service.isPurchasing, isTrue);
    expect(store.lastAutoConsume, Platform.isIOS || Platform.isMacOS);
    store.purchases.add([purchaseOf('small', PurchaseStatus.purchased)]);
    await bought;
    expect(service.balance, 12.5);
    expect(service.isPurchasing, isFalse);
    expect(service.errorMessage, isNull);
    expect(store.calls, contains('complete order-1'));
    expect(api.verified, ['proof-order-1']);
  });

  test(
    'unknown products, a second purchase and refused starts throw',
    () async {
      await service.initialize();
      await expectLater(
        service.purchase('nope'),
        throwsA(
          predicate((e) => '$e' == 'Bad state: Product nope was not found'),
        ),
      );
      store.startsPurchase = false;
      await expectLater(service.purchase('small'), throwsA(isA<StateError>()));
      expect(service.errorMessage, 'The purchase could not be started');
      expect(service.isPurchasing, isFalse);

      store.startsPurchase = true;
      unawaited(service.purchase('small').catchError((_) {}));
      await settle();
      await expectLater(
        service.purchase('big'),
        throwsA(predicate((e) => '$e'.contains('already in progress'))),
      );
    },
  );

  final failures = <String, (PurchaseDetails, String)>{
    'canceled': (
      purchaseOf('small', PurchaseStatus.canceled),
      'Purchase canceled',
    ),
    'store error': (
      purchaseOf(
        'small',
        PurchaseStatus.error,
        error: IAPError(source: 's', code: 'c', message: 'card declined'),
      ),
      'card declined',
    ),
  };
  for (final MapEntry(key: name, value: (update, message))
      in failures.entries) {
    test('$name: the purchase fails with "$message"', () async {
      await service.initialize();
      final bought = service.purchase('small');
      await settle();
      store.purchases.add([update]);
      await expectLater(bought, throwsA(anything));
      expect(service.errorMessage, message);
      expect(service.isPurchasing, isFalse);
    });
  }

  test('a backend that doesn\'t confirm leaves the transaction open', () async {
    api.reply = {'success': false};
    await service.initialize();
    final bought = service.purchase('small');
    await settle();
    store.purchases.add([purchaseOf('small', PurchaseStatus.purchased)]);
    await expectLater(bought, throwsA(anything));
    expect(service.errorMessage, 'The store purchase could not be verified');
    expect(store.calls, isNot(contains('complete order-1')));
  });

  test('a backend error message reaches the user', () async {
    api.failure = DioException(
      requestOptions: RequestOptions(),
      response: Response(
        requestOptions: RequestOptions(),
        statusCode: 409,
        data: {'message': 'already credited'},
      ),
    );
    await service.initialize();
    store.purchases.add([purchaseOf('small', PurchaseStatus.restored)]);
    await settle();
    expect(service.errorMessage, 'already credited');
  });

  test(
    'a pending purchase shows as purchasing; duplicates verify once',
    () async {
      await service.initialize();
      store.purchases.add([purchaseOf('small', PurchaseStatus.pending)]);
      await settle();
      expect(service.isPurchasing, isTrue);

      api.gate = Completer<void>();
      final update = purchaseOf('small', PurchaseStatus.purchased);
      store.purchases.add([update]);
      store.purchases.add([update]);
      await settle();
      api.gate!.complete();
      await settle();
      expect(api.verified, ['proof-order-1']);
      expect(service.balance, 12.5);
    },
  );

  test('recoverPurchases restores and refreshes the balance', () async {
    await service.recoverPurchases();
    expect(store.calls, ['restore']);
    expect(refreshes, 1);
  });
}
