import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_logged_in.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_login_by_code.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/motion/premium_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AccountScreenState { login, loginByCode }

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  AccountScreenState state = AccountScreenState.login;

  void _navigateTo(AccountScreenState newState) {
    setState(() {
      state = newState;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PremiumSwitcher(child: _buildView());
  }

  Widget _buildView() {
    final authState = ref.watch(authProvider);

    return authState.when(
      data: (user) {
        if (user.isLoggedIn) {
          return _buildLoggedInView(user);
        } else {
          if (state == AccountScreenState.login) {
            return _buildLoginView();
          }
          return _buildLoginByCodeView();
        }
      },
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
      error: (error, stack) => Center(
        child: Text(
          '${AppLocalizations.of(context).error}: $error',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildLoginView() {
    return PremiumLogin(
      ref: ref,
      navigateToLoginByCode: () => _navigateTo(AccountScreenState.loginByCode),
    );
  }

  Widget _buildLoginByCodeView() {
    return PremiumLoginByCode(
      navigateToLogin: () => _navigateTo(AccountScreenState.login),
    );
  }

  Widget _buildLoggedInView(AuthData user) {
    return PremiumLoggedIn(ref: ref, email: user.email, isGuest: user.isGuest);
  }
}
