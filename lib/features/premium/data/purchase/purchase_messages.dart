import 'package:dio/dio.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// The message shown for a purchase [error]: the backend's own message
/// when it sent one.
String purchaseErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;

    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }

    return error.message ?? 'Network request failed';
  }

  return error.toString().replaceFirst('Bad state: ', '');
}

/// What a store update other than purchased/restored means for the
/// screen: whether a purchase is still under way, and the error, if any.
typedef PurchaseStreamUpdate = ({
  String outcome,
  bool purchasing,
  String? errorMessage,
});

/// The update for [purchase], or null when it is purchased or restored
/// (those are verified) or of an unknown kind.
PurchaseStreamUpdate? purchaseStreamUpdate(PurchaseDetails purchase) {
  switch (purchase.status) {
    case PurchaseStatus.pending:
      return (outcome: 'pending', purchasing: true, errorMessage: null);
    case PurchaseStatus.error:
      return (
        outcome: 'error',
        purchasing: false,
        errorMessage: purchase.error?.message ?? 'Purchase failed',
      );
    case PurchaseStatus.canceled:
      return (
        outcome: 'canceled',
        purchasing: false,
        errorMessage: 'Purchase canceled',
      );
    default:
      return null;
  }
}
