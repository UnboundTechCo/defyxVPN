import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/data/api/premium_api_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';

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

  Future<void> _handleSignOut() async {
    final l10n = AppLocalizations.of(context);

    if (isSigningOut) return;

    try {
      setState(() => isSigningOut = true);

      await widget.ref.read(authProvider.notifier).logout();

      await widget.ref
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true);

      if (!mounted) return;

      ToastUtil.showToast(l10n.signOutSuccess);
    } finally {
      if (mounted) {
        setState(() => isSigningOut = false);
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    final l10n = AppLocalizations.of(context);
    if (isSigningOut || isDeletingAccount) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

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

      if (!mounted) return;
      ToastUtil.showToast(l10n.deleteAccountSuccess);
      Navigator.of(context).pop();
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

  /// Who is signed in: the email, or a note that it's a guest account.
  Widget? _buildAccountLine(AppLocalizations l10n) {
    final style = TextStyle(
      fontSize: 17.sp,
      fontFamily: AppTheme.fontFamily,
      color: Colors.black.withValues(alpha: 0.5),
      height: 1.4,
    );

    if (widget.email.isNotEmpty) {
      return RichText(
        text: TextSpan(
          style: style,
          children: [
            TextSpan(text: '${l10n.signedInAs} '),
            TextSpan(
              text: widget.email,
              style: const TextStyle(color: Color(0xFF5374BD)),
            ),
            const TextSpan(text: '.'),
          ],
        ),
      );
    }

    if (widget.isGuest) return Text(l10n.signedInAsGuest, style: style);

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accountLine = _buildAccountLine(l10n);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (accountLine != null) ...[
                SizedBox(height: 18.h),
                accountLine,
                SizedBox(height: 18.h),
              ],
              Text(
                l10n.premiumImportDescription,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: AppTheme.fontFamily,
                  color: Colors.black.withValues(alpha: 0.5),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Text(
                    l10n.planningToExit.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: AppTheme.fontFamily,
                      height: 1.4,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  TvFocusRing(
                    borderRadius: BorderRadius.circular(4.r),
                    ringOutset: 3,
                    child: InkWell(
                      onTap: isSigningOut || isDeletingAccount
                          ? null
                          : _handleSignOut,
                      child: Text(
                        l10n.signOut.toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 12.sp,
                          height: 1.4,
                          color: const Color(0xFFFF4C4C),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              AppButton(
                onPressed: isSigningOut || isDeletingAccount
                    ? null
                    : _handleDeleteAccount,
                label: l10n.deleteAccount.toUpperCase(),
                variant: AppButtonVariant.error,
                size: AppButtonSize.small,
                width: 100.w,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
