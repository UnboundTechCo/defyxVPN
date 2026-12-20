import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/app_text_field.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PremiumLoginByCode extends ConsumerStatefulWidget {
  final VoidCallback navigateToLogin;

  const PremiumLoginByCode({super.key, required this.navigateToLogin});

  @override
  ConsumerState<PremiumLoginByCode> createState() => _PremiumLoginByCodeState();
}

class _PremiumLoginByCodeState extends ConsumerState<PremiumLoginByCode> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitLoginByCodeData() async {
    final l10n = AppLocalizations.of(context);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => isSubmitting = true);

    try {
      final code = _codeController.text.trim();
      final device = await Register(ref: ref).describeDevice();
      final tokens = await VpnPorts.login.loginByCode(code, device);

      if (tokens.accessToken.isEmpty) {
        ToastUtil.showToast(l10n.loginFailed);
        return;
      }

      await ref.read(authProvider.notifier).loginByCode(tokens);

      await ref
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true);

      ToastUtil.showToast(l10n.loginSuccess);

      if (mounted) Navigator.of(context).pop();
    } catch (e, stackTrace) {
      AppLog.error('Login by code failed: $e', stackTrace);
      ToastUtil.showToast(errorMessage(e, l10n.loginFailed));
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fontSize = (16.0 * (1.sw / 375.0)).clamp(14.0, 18.0).toDouble();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.premiumLoginByCodeDescription,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontFamily: AppTheme.fontFamily,
                    color: Colors.black.withValues(alpha: 0.5),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),
                AppTextField(
                  controller: _codeController,
                  label: l10n.code.toUpperCase(),
                  hintText: l10n.codeHint,
                  prefixIcon: Icons.vpn_key,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.codeValidation
                      : null,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20.h),
                AppButton(
                  label: l10n.login,
                  onPressed: _submitLoginByCodeData,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.primary,
                  isLoading: isSubmitting,
                ),
                SizedBox(height: 10.h),
                AppButton(
                  label: l10n.backToLoginByEmail,
                  onPressed: widget.navigateToLogin,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.secondary,
                  isLoading: isSubmitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
