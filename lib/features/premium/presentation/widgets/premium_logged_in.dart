import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/active_plans.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_account_parts.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/account_confirm_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PremiumLoggedIn extends StatefulWidget {
  final WidgetRef ref;
  final String email;
  final bool isGuest;

  const PremiumLoggedIn({
    super.key,
    required this.ref,
    required this.email,
    this.isGuest = false,
  });

  static Future<void> show(
    BuildContext context,
    WidgetRef ref,
    String email, {
    bool isGuest = false,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PremiumLoggedIn(ref: ref, email: email, isGuest: isGuest),
      ),
    );
  }

  @override
  State<PremiumLoggedIn> createState() => _PremiumLoggedInState();
}

class _PremiumLoggedInState extends State<PremiumLoggedIn> {
  bool isSigningOut = false;
  bool isDeletingAccount = false;

  bool get _busy => isSigningOut || isDeletingAccount;

  /// Asks in a toast, or on TV in a dialog, which takes the remote's focus.
  Future<void> _handleSignOut() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    // The toast can outlive this page.
    final container = ProviderScope.containerOf(context, listen: false);
    if (TvSupport.isTv) {
      if (await SignOutDialog.show(context)) await _signOut(container);
      return;
    }
    ToastUtil.confirm(
      l10n,
      '${l10n.signOutTitle} ${l10n.signOutConfirmation}',
      onConfirm: () => _signOut(container),
    );
  }

  Future<void> _signOut(ProviderContainer container) async {
    if (_busy) return;
    if (mounted) setState(() => isSigningOut = true);
    try {
      await container.read(authProvider.notifier).logout();
      await container
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true);
    } finally {
      if (mounted) setState(() => isSigningOut = false);
    }
  }

  Future<void> _handleDeleteAccount() async {
    final l10n = AppLocalizations.of(context);
    if (_busy) return;

    final confirmed = await DeleteAccountDialog.show(context);
    if (!confirmed || !mounted) return;

    try {
      setState(() => isDeletingAccount = true);
      final premiumApi = await widget.ref.read(
        premiumApiServiceProvider.future,
      );
      await premiumApi.deleteAccount();
      await widget.ref.read(authProvider.notifier).logout();
      await widget.ref
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true);

      ToastUtil.showToast(l10n.deleteAccountSuccess, keepOnPageChange: true);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ToastUtil.showToast(
          '${l10n.deleteAccountFailed}: ${error.toString().replaceFirst('Exception: ', '')}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isDeletingAccount = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accountLine = premiumAccountLine(
      l10n,
      email: widget.email,
      isGuest: widget.isGuest,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (accountLine != null) ...[
                      SizedBox(height: 6.h),
                      accountLine,
                      SizedBox(height: 22.h),
                    ],
                    const ActivePlans(),
                    Text(
                      l10n.premiumImportDescription,
                      style: _textStyle(17.sp),
                    ),
                    SizedBox(height: 27.h),
                    // Two lines where one is too short, as with large text.
                    Wrap(
                      spacing: 4.w,
                      children: [
                        Text(
                          l10n.planningToExit.toUpperCase(),
                          style: _textStyle(14.sp),
                        ),
                        AccountLink(
                          label: l10n.signOut,
                          color: const Color(0xFFFF4C4C),
                          onTap: _busy ? null : _handleSignOut,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            DeleteAccountButton(
              deleting: isDeletingAccount,
              onTap: _busy ? null : _handleDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _textStyle(double size) => TextStyle(
    fontSize: size,
    fontFamily: AppTheme.fontFamily,
    color: Colors.black.withValues(alpha: 0.5),
    height: 1.3,
  );
}
