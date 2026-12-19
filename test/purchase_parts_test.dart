import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_messages.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'helpers/fake_purchase_store.dart';

void main() {
  group('purchaseErrorMessage', () {
    final request = RequestOptions(path: '/');

    test('the backend message wins', () {
      final error = DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          data: {'message': 'card declined'},
        ),
      );
      expect(purchaseErrorMessage(error), 'card declined');
    });

    test('otherwise the network message, or a default', () {
      expect(
        purchaseErrorMessage(
          DioException(requestOptions: request, message: 'timeout'),
        ),
        'timeout',
      );
      expect(
        purchaseErrorMessage(DioException(requestOptions: request)),
        'Network request failed',
      );
    });

    test('state errors lose their prefix', () {
      expect(purchaseErrorMessage(StateError('No store')), 'No store');
    });
  });

  test('stream updates other than purchased and restored', () {
    expect(purchaseStreamUpdate(purchaseOf('a', PurchaseStatus.pending)), (
      outcome: 'pending',
      purchasing: true,
      errorMessage: null,
    ));
    expect(purchaseStreamUpdate(purchaseOf('a', PurchaseStatus.canceled)), (
      outcome: 'canceled',
      purchasing: false,
      errorMessage: 'Purchase canceled',
    ));
    expect(
      purchaseStreamUpdate(purchaseOf('a', PurchaseStatus.error))!.errorMessage,
      'Purchase failed',
    );
    expect(
      purchaseStreamUpdate(purchaseOf('a', PurchaseStatus.purchased)),
      isNull,
    );
    expect(
      purchaseStreamUpdate(purchaseOf('a', PurchaseStatus.restored)),
      isNull,
    );
  });

  group('diagnostic fields', () {
    List<String> fields({String? productId, String? outcome, Object? error}) =>
        purchaseDiagnosticFields(
          correlationId: 'c1',
          stage: 'purchase_request',
          appVersion: '1.2',
          buildNumber: '7',
          os: 'ios',
          osVersion: '18.0',
          productId: productId,
          outcome: outcome,
          error: error,
        );

    test('the fixed fields come first, in order', () {
      expect(fields(productId: 'small', outcome: 'started'), [
        'correlation_id=c1',
        'stage=purchase_request',
        'app_version=1.2',
        'build=7',
        'os=ios',
        'os_version="18.0"',
        'product_id=small',
        'outcome="started"',
      ]);
    });

    test('store, platform and other errors add their details', () {
      final store = IAPError(
        source: 'app_store',
        code: 'declined',
        message: 'no',
      );
      expect(fields(error: store).skip(6), [
        'error_source=app_store',
        'error_code=declined',
        'error_message="no"',
      ]);
      expect(fields(error: PlatformException(code: 'x')).skip(6), [
        'error_code=x',
      ]);
      expect(fields(error: StateError('s')).skip(6), ['error_type=StateError']);
    });
  });
}
