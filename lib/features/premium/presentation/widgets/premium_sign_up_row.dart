import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "No account? Sign up", under the login form.
class PremiumSignUpRow extends StatelessWidget {
  const PremiumSignUpRow({super.key, required this.onSignUp});

  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Text(
          '${l10n.noAccount} '.toUpperCase(),
          style: TextStyle(
            fontSize: 12.sp,
            fontFamily: AppTheme.fontFamily,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        TvFocusable(
          onTap: onSignUp,
          behavior: HitTestBehavior.deferToChild,
          borderRadius: BorderRadius.circular(4.r),
          ringOutset: 3,
          child: Text(
            l10n.signUp.toUpperCase(),
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.blue,
            ),
          ),
        ),
      ],
    );
  }
}
