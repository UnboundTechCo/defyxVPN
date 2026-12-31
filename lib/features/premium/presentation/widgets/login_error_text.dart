import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

/// What a failed login tells the user: what to do when it never reached the
/// server, in the app's language, else the reason it came back with.
String loginErrorText(Object error, AppLocalizations l10n) {
  if (error is ApiException && error.code == ApiException.serverUnreachable) {
    return l10n.loginServerUnreachable;
  }
  return errorMessage(error, l10n.loginFailed);
}
