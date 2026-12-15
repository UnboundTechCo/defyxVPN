import 'package:defyx_vpn/l10n/app_localizations.dart';

/// The login form's email check: anything but empty.
String? validateLoginEmail(String? value, AppLocalizations l10n) =>
    value == null || value.isEmpty ? l10n.emailValidation : null;

/// The login form's password check: not empty, at least six characters.
String? validateLoginPassword(String? value, AppLocalizations l10n) {
  if (value == null || value.isEmpty) {
    return l10n.passwordValidation;
  }
  if (value.length < 6) return l10n.passwordMinLength;
  return null;
}
