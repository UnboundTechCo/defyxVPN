import 'dart:async';

import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';

/// A store the tests control: [purchases] is the purchase stream, and every
/// call is recorded in [calls].
class FakePurchaseStore extends InAppPurchasePlatform {
  final purchases = StreamController<List<PurchaseDetails>>.broadcast();
  final calls = <String>[];
  bool available = true;
  bool startsPurchase = true;
  IAPError? queryError;
  List<ProductDetails> products = [];
  List<String> notFound = [];
  bool? lastAutoConsume;

  /// Makes this the store InAppPurchase talks to. InAppPurchase.instance
  /// registers the store of the target platform on first use (Android's
  /// connects to billing at once), so it is created for one that has none.
  void install() {
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    InAppPurchase.instance;
    debugDefaultTargetPlatformOverride = null;
    InAppPurchasePlatform.instance = this;
  }

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchases.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    calls.add('query ${ids.join(',')}');
    return ProductDetailsResponse(
      productDetails: products,
      notFoundIDs: notFound,
      error: queryError,
    );
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    calls.add('buy ${purchaseParam.productDetails.id}');
    lastAutoConsume = autoConsume;
    return startsPurchase;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      calls.add('complete ${purchase.purchaseID}');

  @override
  Future<void> restorePurchases({String? applicationUserName}) async =>
      calls.add('restore');
}

ProductDetails product(String id, double price) => ProductDetails(
  id: id,
  title: id,
  description: id,
  price: '\$$price',
  rawPrice: price,
  currencyCode: 'USD',
);

PurchaseDetails purchaseOf(
  String productId,
  PurchaseStatus status, {
  String id = 'order-1',
  IAPError? error,
  bool pendingComplete = true,
}) =>
    PurchaseDetails(
        purchaseID: id,
        productID: productId,
        verificationData: PurchaseVerificationData(
          localVerificationData: 'local',
          serverVerificationData: 'proof-$id',
          source: 'test',
        ),
        transactionDate: '0',
        status: status,
      )
      ..error = error
      ..pendingCompletePurchase = pendingComplete;

/// Answers /iap/verify with [reply], or throws [failure].
class FakePremiumApi extends PremiumApiService {
  FakePremiumApi() : super(baseUrl: '');

  Map<String, dynamic>? reply = {'success': true, 'balance': 12.5};
  Object? failure;
  final verified = <String>[];
  Completer<void>? gate;

  @override
  Future<Response<Map<String, dynamic>>> verifyAndCredit(
    PurchaseDetails purchase,
  ) async {
    verified.add(purchase.verificationData.serverVerificationData);
    await gate?.future;
    if (failure != null) throw failure!;
    return Response(
      requestOptions: RequestOptions(path: '/iap/verify'),
      statusCode: 200,
      data: reply,
    );
  }
}

class FakePremiumApiNotifier extends PremiumApiServiceNotifier {
  FakePremiumApiNotifier(this.api);

  final FakePremiumApi api;

  @override
  Future<PremiumApiService> build() async => api;
}
