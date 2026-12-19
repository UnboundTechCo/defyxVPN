import 'dart:io';

import 'package:defyx_vpn/features/premium/data/purchase/balance_products.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_messages.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Credits Google Play purchases that were paid for but never credited, such
/// as when the app closed before verification. The backend consumes a
/// purchase once it credits it, so one still held by Play was not credited,
/// and Play will not sell that product again until it is consumed.
class GooglePlayRecovery {
  GooglePlayRecovery({
    required InAppPurchase store,
    required Set<String> productIds,
    required Set<String> processing,
    required Future<void> Function(PurchaseDetails purchase) credit,
    required PurchaseDiagnostics Function() log,
    required Future<void> Function() refreshBalance,
  }) : _store = store,
       _productIds = productIds,
       _processing = processing,
       _credit = credit,
       _log = log,
       _refreshBalance = refreshBalance;

  final InAppPurchase _store;
  final Set<String> _productIds;
  final Set<String> _processing;
  final Future<void> Function(PurchaseDetails) _credit;
  final PurchaseDiagnostics Function() _log;
  final Future<void> Function() _refreshBalance;
  Future<void>? _pending;
  int _recoveredCount = 0;

  /// Credits paid Google Play purchases that were never credited, apart
  /// from starting a new purchase. Does nothing on other platforms or when
  /// the store is unavailable; throws if the recovery fails.
  Future<void> runIfStoreAvailable() async {
    if (!Platform.isAndroid || !await _store.isAvailable()) return;
    await run();
  }

  /// Runs the recovery, or joins the one under way. Does nothing off
  /// Android. Throws when the purchases cannot be queried or one of them
  /// cannot be credited, so a retry is possible before the user buys the
  /// same product.
  Future<void> run() async {
    if (!Platform.isAndroid) return;

    final pending = _pending;
    if (pending != null) return pending;

    late final Future<void> recovery;
    recovery = _recoverAndRefreshBalance().whenComplete(() {
      if (identical(_pending, recovery)) _pending = null;
    });
    _pending = recovery;
    await recovery;
  }

  /// The refresh lives here, on the shared run, so it happens even if the
  /// screen that started or joined the recovery is gone by the time it ends.
  Future<void> _recoverAndRefreshBalance() async {
    _recoveredCount = 0;
    try {
      await _recover();
    } finally {
      if (_recoveredCount > 0) await _refreshBalance();
    }
  }

  Future<void> _recover() async {
    final QueryPurchaseDetailsResponse response;
    try {
      response = await _store
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .queryPastPurchases();
    } catch (error) {
      _log().log('purchase_recovery', error: error);
      rethrow;
    }

    if (response.error != null) {
      _log().log('purchase_recovery', error: response.error);
      throw StateError(response.error!.message);
    }

    Object? firstFailure;
    for (final purchase in response.pastPurchases) {
      if (purchase.status != PurchaseStatus.purchased ||
          !_productIds.contains(purchase.productID)) {
        continue;
      }
      final failure = await _recoverOne(purchase);
      firstFailure ??= failure;
    }

    if (firstFailure != null) {
      throw StateError(
        'A previous purchase could not be credited: '
        '${purchaseErrorMessage(firstFailure)}',
      );
    }
  }

  /// Credits [purchase] unless it is already being credited; returns the
  /// error when that failed.
  Future<Object?> _recoverOne(PurchaseDetails purchase) async {
    final key = purchaseKeyOf(
      purchase.purchaseID,
      purchase.verificationData.serverVerificationData,
    );
    if (!_processing.add(key)) return null;

    final productId = purchase.productID;
    try {
      _log().log('purchase_recovery', productId: productId, outcome: 'started');
      await _credit(purchase);
      _log().log(
        'purchase_recovery',
        productId: productId,
        outcome: 'credited',
      );
      _recoveredCount++;
      return null;
    } catch (error) {
      _log().log('purchase_recovery', productId: productId, error: error);
      return error;
    } finally {
      _processing.remove(key);
    }
  }
}
