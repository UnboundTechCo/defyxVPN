import 'package:defyx_vpn/core/purchase/purchase_service.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/modules/premium/presentation/widgets/premium_wallet_topup_form.dart';
import 'package:defyx_vpn/modules/premium/presentation/widgets/premium_wallet_view.dart';
import 'package:defyx_vpn/modules/premium/providers/premium_wallet_provider.dart';
import 'package:defyx_vpn/modules/settings/providers/auth_provider.dart';
import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  bool _showTopUpForm = false;
  late final BalancePurchaseService _recoveryService;

  @override
  void initState() {
    super.initState();
    _recoveryService = BalancePurchaseService(
      ref: ref,
      productIds: balanceProductIds,
      refreshBalance: _refreshBalance,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _recoverPurchases();
      if (mounted && _recoveryService.recoveredCount > 0) {
        await _refreshBalance();
      }
    });
  }

  @override
  void dispose() {
    _recoveryService.dispose();
    super.dispose();
  }

  Future<void> _refreshBalance() async {
    ref.invalidate(balanceProvider);
    await ref.read(balanceProvider.future);
  }

  Future<void> _recoverPurchases() async {
    if (!mounted) return;
    try {
      final auth = await ref.read(authProvider.future);
      if (!mounted || !auth.isLoggedIn) return;
      await _recoveryService.recoverPendingPurchases();
    } catch (error) {
      if (mounted) ToastUtil.showToast(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final premiumUser = ref.watch(balanceProvider);

    return premiumUser.when(
      data: (balance) {
        if (_showTopUpForm) {
          return PremiumTopUp(
            currentBalance: balance,
            ref: ref,
            closeTopUpForm: () => setState(() => _showTopUpForm = false),
          );
        }

        return PremiumWalletView(
          balance: balance,
          isLoading: false,
          showTopUpForm: () => setState(() => _showTopUpForm = true),
          recoverPurchases: _recoverPurchases,
          ref: ref,
        );
      },
      loading: () => PremiumWalletView(
        balance: 0.0,
        isLoading: true,
        showTopUpForm: () => setState(() => _showTopUpForm = true),
        recoverPurchases: _recoverPurchases,
        ref: ref,
      ),
      error: (error, stack) => Center(
        child: Text(
          '${AppLocalizations.of(context).error}: $error',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}
