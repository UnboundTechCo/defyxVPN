import 'package:defyx_vpn/features/premium/data/purchase/purchase_diagnostics.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_messages.dart';
import 'package:defyx_vpn/features/premium/data/purchase/purchase_verification.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Handles the store's purchase stream: reports pending, failed and
/// canceled purchases, and has each purchased or restored one verified and
/// credited once. The results go to the callbacks, which run where the
/// failure of a step is logged with its stage.
class PurchaseStreamHandler {
  PurchaseStreamHandler({
    required WidgetRef ref,
    required PurchaseVerification Function() verification,
    required PurchaseDiagnostics Function() log,
    required void Function(PurchaseStreamUpdate update) onUpdate,
    required void Function(double balance) onBalance,
    required VoidCallback onCredited,
    required void Function(Object error) onFailed,
  }) : _ref = ref,
       _verification = verification,
       _log = log,
       _onUpdate = onUpdate,
       _onBalance = onBalance,
       _onCredited = onCredited,
       _onFailed = onFailed;

  final WidgetRef _ref;
  final PurchaseVerification Function() _verification;
  final PurchaseDiagnostics Function() _log;
  final void Function(PurchaseStreamUpdate) _onUpdate;
  final void Function(double) _onBalance;
  final VoidCallback _onCredited;
  final void Function(Object) _onFailed;
  final Set<String> _processing = <String>{};

  Future<void> handle(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final status = purchase.status;
      if (status == PurchaseStatus.purchased ||
          status == PurchaseStatus.restored) {
        _log().log(
          'purchase_stream',
          productId: purchase.productID,
          outcome: status.name,
        );
        await _verifyAndCredit(purchase);
        continue;
      }

      final update = purchaseStreamUpdate(purchase);
      if (update == null) continue;
      _log().log(
        'purchase_stream',
        productId: purchase.productID,
        outcome: update.outcome,
        error: status == PurchaseStatus.error ? purchase.error : null,
      );
      _onUpdate(update);
    }
  }

  void handleError(Object error) {
    _log().log('purchase_stream', outcome: 'stream_error', error: error);
    _onFailed(error);
  }

  Future<void> _verifyAndCredit(PurchaseDetails purchase) async {
    final proof = purchase.verificationData.serverVerificationData;
    final key = purchase.purchaseID ?? proof;
    if (!_processing.add(key)) return;

    var failureStage = 'backend_verification';
    try {
      final verification = _verification();
      _onBalance(await verification.verify(_ref, purchase));
      if (purchase.pendingCompletePurchase) {
        failureStage = 'transaction_completion';
        await verification.complete(purchase);
      }
      _onCredited();
    } catch (error) {
      _log().log(failureStage, productId: purchase.productID, error: error);
      _onFailed(error);
    } finally {
      _processing.remove(key);
    }
  }
}
