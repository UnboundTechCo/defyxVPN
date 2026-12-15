import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/features/premium/data/purchase/balance_purchase_service.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/premium/application/premium_wallet_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/topup_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PremiumTopUp extends StatefulWidget {
  const PremiumTopUp({
    super.key,
    required this.currentBalance,
    required this.ref,
    required this.closeTopUpForm,
  });

  final double currentBalance;
  final WidgetRef ref;
  final VoidCallback closeTopUpForm;

  @override
  State<PremiumTopUp> createState() => _PremiumTopUpState();
}

class _PremiumTopUpState extends State<PremiumTopUp> {
  final List<int> _amountOptions = [1, 2, 3, 5, 10];
  int? _selectedAmount;
  bool _isProcessing = false;
  late final BalancePurchaseService _purchaseService;

  @override
  void initState() {
    super.initState();
    _purchaseService = BalancePurchaseService(
      ref: widget.ref,
      productIds: const {
        'de.unboundtech.defyxvpn.balance.1',
        'de.unboundtech.defyxvpn.balance.2',
        'de.unboundtech.defyxvpn.balance.3',
        'de.unboundtech.defyxvpn.balance.5',
        'de.unboundtech.defyxvpn.balance.10',
      },
      refreshBalance: refreshBalance,
    );
  }

  @override
  void dispose() {
    _purchaseService.dispose();
    super.dispose();
  }

  Future<void> refreshBalance() async {
    widget.ref.invalidate(balanceProvider);
    await widget.ref.read(balanceProvider.future);
  }

  Future<void> _handleTopUpPayment() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final isLoggedIn = widget.ref.read(authProvider.notifier).isLoggedIn;
      if (!isLoggedIn) {
        final registered = await Register(
          ref: widget.ref,
        ).guestModeLoginApple();
        if (!mounted || !registered) return;
      }

      final amount = _selectedAmount;
      if (amount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).selectAmount)),
        );
        return;
      }

      await _purchaseService.initialize();
      if (_purchaseService.errorMessage != null) {
        throw StateError(_purchaseService.errorMessage!);
      }

      await _purchaseService.purchase(
        'de.unboundtech.defyxvpn.balance.$amount',
      );

      await refreshBalance();
      if (!mounted) return;
      await showTopUpSuccessDialog(
        context,
        onContinue: () {
          widget.closeTopUpForm();
          setState(() => _selectedAmount = null);
        },
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final amountIsSelected = _selectedAmount != null;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocalizations.of(context).selectTopUpAmount,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w300,
                ),
              ),
              SizedBox(height: 24.h),
              TopUpAmountPicker(
                options: _amountOptions,
                selected: _selectedAmount,
                onSelected: (amount) =>
                    setState(() => _selectedAmount = amount),
              ),
              SizedBox(height: 24.h),
              AppButton(
                label: AppLocalizations.of(context).purchaseCredits,
                onPressed: _handleTopUpPayment,
                variant: AppButtonVariant.blue,
                size: AppButtonSize.medium,
                round: AppButtonRound.circle,
                isLoading: _isProcessing,
                isDisabled: !amountIsSelected,
              ),
              SizedBox(height: 16.h),
              AppButton(
                label: AppLocalizations.of(context).back,
                onPressed: widget.closeTopUpForm,
                variant: AppButtonVariant.tertiary,
                size: AppButtonSize.medium,
                round: AppButtonRound.circle,
                isLoading: _isProcessing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
