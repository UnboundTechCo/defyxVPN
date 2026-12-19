import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// The store side of the balance top-up: the product query, the purchase,
/// the backend's check of it, and finishing the store transaction. Each step is
/// logged to [_log].
class PurchaseVerification {
  PurchaseVerification(this._store, this._log, this._premiumApi);

  final InAppPurchase _store;
  final PurchaseDiagnostics _log;
  final Future<PremiumApiService> Function() _premiumApi;

  /// The products for [ids], cheapest first, and the ids the store doesn't
  /// know. Throws when the query fails.
  Future<(List<ProductDetails>, Set<String>)> queryProducts(
    Set<String> ids,
  ) async {
    _log.log('product_query', outcome: 'started ids=${ids.join(',')}');
    final response = await _store.queryProductDetails(ids);

    if (response.error != null) {
      _log.log('product_query', error: response.error);
      throw StateError(response.error!.message);
    }

    final products = response.productDetails.toList()
      ..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
    final missing = response.notFoundIDs.toSet();
    _log.log(
      'product_query',
      outcome:
          'success returned=${products.length} not_found=${missing.join(',')}',
    );
    return (products, missing);
  }

  /// Starts buying [product], then waits for [credited] (the stream's
  /// verified purchase), at most two minutes.
  Future<void> buy(ProductDetails product, Future<void> credited) async {
    final started = await _store.buyConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
      // StoreKit requires true. On Google Play the backend consumes the
      // purchase once it credits it, and refuses one the app consumed.
      autoConsume: Platform.isIOS || Platform.isMacOS,
    );
    if (!started) {
      throw StateError('The purchase could not be started');
    }
    _log.log('purchase_request', productId: product.id, outcome: 'accepted');

    await credited.timeout(
      const Duration(minutes: 2),
      onTimeout: () =>
          throw TimeoutException('The purchase verification timed out'),
    );
  }

  /// Has the backend verify [purchase] and credit it, logging the start and
  /// end; returns the new balance. Throws when it could not be verified.
  Future<double> verify(PurchaseDetails purchase) async {
    _log.log(
      'backend_verification',
      productId: purchase.productID,
      outcome: 'started',
    );
    final balance = await credit(purchase);
    _log.log(
      'backend_verification',
      productId: purchase.productID,
      outcome: 'verified',
    );
    return balance;
  }

  /// Has the backend verify [purchase] and credit the balance; returns the
  /// new balance. For Google Play the backend also consumes the purchase.
  Future<double> credit(PurchaseDetails purchase) async {
    final premiumService = await _premiumApi();
    final response = await premiumService.verifyAndCredit(purchase);

    final data = response.data;
    final value = data?['balance'];
    final verified = data?['success'] == true && value is num;
    _log.log(
      'backend_verification_response',
      productId: purchase.productID,
      outcome: 'http=${response.statusCode} verified=$verified',
    );

    if (!verified) {
      throw StateError('The store purchase could not be verified');
    }
    return value.toDouble();
  }

  /// Finishes the store transaction of a verified [purchase].
  Future<void> complete(PurchaseDetails purchase) async {
    _log.log(
      'transaction_completion',
      productId: purchase.productID,
      outcome: 'started',
    );
    await _store.completePurchase(purchase);
    _log.log(
      'transaction_completion',
      productId: purchase.productID,
      outcome: 'completed',
    );
  }
}
