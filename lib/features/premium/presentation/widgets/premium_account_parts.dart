import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Who is signed in: the email, or a note that it's a guest account; null
/// for neither.
Widget? premiumAccountLine(
  AppLocalizations l10n, {
  required String email,
  required bool isGuest,
}) {
  final style = TextStyle(
    fontSize: 17.sp,
    fontFamily: AppTheme.fontFamily,
    color: Colors.black.withValues(alpha: 0.5),
    height: 1.4,
  );

  if (email.isNotEmpty) {
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '${l10n.signedInAs} '),
          TextSpan(
            text: email,
            style: const TextStyle(color: Color(0xFF5374BD)),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }

  if (isGuest) return _guestLine(l10n, style);

  return null;
}

/// "You are currently signed in with a guest account.", its "guest account"
/// in bold.
Widget _guestLine(AppLocalizations l10n, TextStyle style) {
  final account = l10n.guestAccount;
  final line = l10n.signedInAsGuest(account);
  final at = line.indexOf(account);
  if (at < 0) return Text(line, style: style);
  return Text.rich(
    TextSpan(
      style: style,
      children: [
        TextSpan(text: line.substring(0, at)),
        TextSpan(
          text: account,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: line.substring(at + account.length)),
      ],
    ),
  );
}

/// A small upper-case text button, such as "Sign out"; it does nothing while
/// [onTap] is null.
class AccountLink extends StatelessWidget {
  const AccountLink({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TvFocusRing(
    borderRadius: BorderRadius.circular(4.r),
    ringOutset: 3,
    child: InkWell(
      onTap: onTap,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 12.sp,
          height: 1.4,
          color: color,
        ),
      ),
    ),
  );
}

/// "Delete account" at the foot of the account page: grey and small, as few
/// ever need it. A spinner takes its place while [deleting].
class DeleteAccountLink extends StatelessWidget {
  const DeleteAccountLink({
    super.key,
    required this.deleting,
    required this.onTap,
  });

  final bool deleting;
  final VoidCallback? onTap;

  static const _color = Color(0xFF8E8E93);

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 20.h),
    child: Center(
      child: deleting
          ? SizedBox.square(
              dimension: 16.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: _color,
              ),
            )
          : AccountLink(
              label: AppLocalizations.of(context).deleteAccount,
              color: _color,
              onTap: onTap,
            ),
    ),
  );
}
