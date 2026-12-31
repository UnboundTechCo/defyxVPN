import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/app_text_field.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/login_error_text.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/login_validators.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_sign_up_row.dart';
import 'package:defyx_vpn/shared/web_view/custom_webview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum _SignIn { password, apple }

class PremiumLogin extends StatefulWidget {
  final WidgetRef ref;
  final VoidCallback navigateToLoginByCode;

  const PremiumLogin({
    super.key,
    required this.ref,
    required this.navigateToLoginByCode,
  });

  @override
  State<PremiumLogin> createState() => _PremiumLoginState();
}

class _PremiumLoginState extends State<PremiumLogin> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// The sign-in under way: only its button spins, the others are disabled.
  _SignIn? _pending;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLoginData() async {
    final l10n = AppLocalizations.of(context);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      setState(() => _pending = _SignIn.password);

      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final device = await Register(ref: widget.ref).describeDevice();
      final tokens = await VpnPorts.login.login(email, password, device);

      if (tokens.accessToken.isEmpty) {
        ToastUtil.showToast(l10n.loginFailed);
        return;
      }

      await widget.ref.read(authProvider.notifier).login(email, tokens);

      await widget.ref
          .read(flowlineServiceProvider)
          .saveFlowline(offlineMode: false, forceUpdate: true);

      if (mounted) Navigator.of(context).pop();
    } catch (e, stack) {
      AppLog.error('$e\n$stack');
      ToastUtil.showToast(loginErrorText(e, l10n));
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _openSignUpPage() async {
    if (Platform.isIOS) {
      await Register(ref: widget.ref).registerByApple();
      return;
    }

    final l10n = AppLocalizations.of(context);
    final url = dotenv.env["WEBSITE_SIGN_UP"];

    if (url == null || url.isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomWebViewScreen(url: url, title: l10n.signUp),
      ),
    );
  }

  Future<void> _loginByApple() async {
    final register = Register(ref: widget.ref);
    setState(() => _pending = _SignIn.apple);
    await register.registerByApple();
    // Signed in, the account page has taken this form's place.
    if (mounted) setState(() => _pending = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fontSize = (16.0 * (1.sw / 375.0)).clamp(14.0, 18.0).toDouble();
    final isApple = Platform.isIOS || Platform.isMacOS;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 20.h),
                Text(
                  l10n.premiumLoginDescription,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontFamily: AppTheme.fontFamily,
                    color: Colors.black.withValues(alpha: 0.5),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 20.h),
                AppTextField(
                  controller: _emailController,
                  label: l10n.email.toUpperCase(),
                  hintText: l10n.emailHint,
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => validateLoginEmail(value, l10n),
                ),
                SizedBox(height: 16.h),
                AppTextField(
                  controller: _passwordController,
                  label: l10n.password.toUpperCase(),
                  hintText: l10n.passwordHint,
                  prefixIcon: Icons.lock,
                  obscureText: true,
                  validator: (value) => validateLoginPassword(value, l10n),
                ),
                SizedBox(height: 16.h),
                AppButton(
                  label: l10n.login,
                  onPressed: _submitLoginData,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.primary,
                  isLoading: _pending == _SignIn.password,
                  isDisabled: _pending == _SignIn.apple,
                ),
                if (isApple) ...[
                  SizedBox(height: 10.h),
                  AppButton(
                    label: l10n.continueWithApple,
                    onPressed: _loginByApple,
                    size: AppButtonSize.medium,
                    variant: AppButtonVariant.blue,
                    isLoading: _pending == _SignIn.apple,
                    isDisabled: _pending == _SignIn.password,
                  ),
                ],
                SizedBox(height: 10.h),
                AppButton(
                  label: l10n.easyLogin,
                  onPressed: widget.navigateToLoginByCode,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.tertiary,
                  isDisabled: _pending != null,
                ),
                SizedBox(height: 24.h),
                PremiumSignUpRow(onSignUp: _openSignUpPage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
