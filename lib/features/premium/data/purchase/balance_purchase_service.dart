import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_messages.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_stream_handler.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_verification.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Tops the wallet balance up through App Store or Google Play: loads the
/// products, buys one, and has the backend verify and credit it.
class BalancePurchaseService extends ChangeNotifier {
  BalancePurchaseService({
    required this.ref,
    required this.productIds,
    required Future<void> Function() refreshBalance,
  }) : _refreshBalance = refreshBalance;

  final WidgetRef ref;
  final Set<String> productIds;
  final Future<void> Function() _refreshBalance;
  final InAppPurchase _store = InAppPurchase.instance;
  late PurchaseDiagnostics _log;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  List<ProductDetails> _products = <ProductDetails>[];

  bool isStoreAvailable = false;
  bool isLoading = false;
  bool isPurchasing = false;
  double balance = 0;
  String? errorMessage;
  Set<String> missingProductIds = <String>{};
  Completer<void>? _purchaseCompletion;

  List<ProductDetails> get products => List.unmodifiable(_products);

  PurchaseVerification get _verification => PurchaseVerification(_store, _log);

  Future<void> initialize() async {
    _log = PurchaseDiagnostics(
      DateTime.now().toUtc().microsecondsSinceEpoch.toRadixString(16),
    );
    _subscription ??= _store.purchaseStream.listen(
      _updates.handle,
      onError: _updates.handleError,
    );

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _log.log('store_availability', outcome: 'started');
      isStoreAvailable = await _store.isAvailable();
      _log.log(
        'store_availability',
        outcome: isStoreAvailable ? 'available' : 'unavailable',
      );

      if (!isStoreAvailable) {
        throw StateError('App Store or Google Play is unavailable');
      }

      await Future.wait(<Future<void>>[
        _loadProducts(),
        Future<void>.sync(_refreshBalance),
      ]);
    } catch (error) {
      _log.log('initialization', error: error);
      errorMessage = purchaseErrorMessage(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadProducts() async {
    final (products, missing) = await _verification.queryProducts(productIds);
    _products = products;
    missingProductIds = missing;
    notifyListeners();
  }

  ProductDetails? productById(String productId) {
    for (final product in _products) {
      if (product.id == productId) return product;
    }
    return null;
  }

  Future<void> purchase(String productId) async {
    if (!isStoreAvailable) {
      throw StateError('App Store or Google Play is unavailable');
    }
    if (isPurchasing) {
      throw StateError('Another purchase is already in progress');
    }
    final product = productById(productId);
    if (product == null) {
      throw StateError('Product $productId was not found');
    }

    isPurchasing = true;
    errorMessage = null;
    final completion = Completer<void>();
    _purchaseCompletion = completion;
    _log.log('purchase_request', productId: productId, outcome: 'started');
    notifyListeners();

    try {
      final started = await _store.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
        autoConsume: Platform.isIOS || Platform.isMacOS,
      );
      if (!started) {
        throw StateError('The purchase could not be started');
      }
      _log.log('purchase_request', productId: productId, outcome: 'accepted');

      await completion.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () =>
            throw TimeoutException('The purchase verification timed out'),
      );
    } catch (error) {
      _log.log('purchase_request', productId: productId, error: error);
      isPurchasing = false;
      errorMessage = purchaseErrorMessage(error);
      notifyListeners();
      rethrow;
    } finally {
      if (identical(_purchaseCompletion, completion)) {
        _purchaseCompletion = null;
      }
    }
  }

  Future<void> recoverPurchases() async {
    errorMessage = null;
    notifyListeners();

    try {
      await _store.restorePurchases();
      await Future<void>.sync(_refreshBalance);
    } catch (error) {
      errorMessage = purchaseErrorMessage(error);
      notifyListeners();
      rethrow;
    }
  }

  late final PurchaseStreamHandler _updates = PurchaseStreamHandler(
    ref: ref,
    verification: () => _verification,
    log: () => _log,
    onUpdate: (update) {
      isPurchasing = update.purchasing;
      errorMessage = update.errorMessage;
      final message = update.errorMessage;
      if (message != null) _completePurchaseWithError(StateError(message));
      notifyListeners();
    },
    onBalance: (value) => balance = value,
    onCredited: () {
      isPurchasing = false;
      errorMessage = null;
      _purchaseCompletion?.complete();
      notifyListeners();
    },
    onFailed: _fail,
  );

  /// The purchase under way failed with [error].
  void _fail(Object error) {
    isPurchasing = false;
    errorMessage = purchaseErrorMessage(error);
    _completePurchaseWithError(error);
    notifyListeners();
  }

  void _completePurchaseWithError(Object error) {
    final completion = _purchaseCompletion;
    if (completion != null && !completion.isCompleted) {
      completion.completeError(error);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
