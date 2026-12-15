import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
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

  if (isGuest) return Text(l10n.signedInAsGuest, style: style);

  return null;
}
