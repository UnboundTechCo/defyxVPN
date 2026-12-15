import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// The store side of the balance top-up: the product query, the backend's
/// check of a purchase, and finishing the store transaction. Each step is
/// logged to [_log].
class PurchaseVerification {
  PurchaseVerification(this._store, this._log);

  final InAppPurchase _store;
  final PurchaseDiagnostics _log;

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

  /// Has the backend verify [purchase] and credit it; returns the new
  /// balance. Throws when the purchase could not be verified.
  Future<double> verify(WidgetRef ref, PurchaseDetails purchase) async {
    _log.log(
      'backend_verification',
      productId: purchase.productID,
      outcome: 'started',
    );
    final premiumService = await ref.read(premiumApiServiceProvider.future);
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

    _log.log(
      'backend_verification',
      productId: purchase.productID,
      outcome: 'verified http=${response.statusCode}',
    );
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
