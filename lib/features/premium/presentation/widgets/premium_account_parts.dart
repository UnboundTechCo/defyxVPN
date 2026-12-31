import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The account's own words in that line stand out: bold and darker.
const _who = TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF454545));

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
    height: 1.3,
  );

  if (email.isNotEmpty) {
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '${l10n.signedInAs} '),
          TextSpan(text: email, style: _who),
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
        TextSpan(text: account, style: _who),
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
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 14.sp,
            height: 1.3,
            color: color,
          ),
        ),
      ),
    ),
  );
}

/// "Delete account" at the foot of the account page: a grey outline, as few
/// ever need it. A spinner takes its label's place while [deleting].
class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({
    super.key,
    required this.deleting,
    required this.onTap,
  });

  final bool deleting;
  final VoidCallback? onTap;

  static const _color = Color(0xFF7F7F7F);

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 26.h),
    child: TvFocusRing(
      borderRadius: BorderRadius.circular(22.r),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(44.w),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: _color,
          disabledForegroundColor: _color.withValues(alpha: 0.5),
          side: BorderSide(
            color: _color.withValues(alpha: onTap == null ? 0.5 : 1),
            width: 1.5.w,
          ),
          shape: const StadiumBorder(),
          textStyle: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        child: deleting
            ? SizedBox.square(
                dimension: 16.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _color,
                ),
              )
            : Text(AppLocalizations.of(context).deleteAccount.toUpperCase()),
      ),
    ),
  );
}
