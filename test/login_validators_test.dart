import 'package:defyx_vpn/features/premium/presentation/widgets/login_validators.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('email must not be empty', () {
    expect(validateLoginEmail(null, l10n), l10n.emailValidation);
    expect(validateLoginEmail('', l10n), l10n.emailValidation);
    expect(validateLoginEmail('a@b.c', l10n), isNull);
  });

  test('password must have at least six characters', () {
    expect(validateLoginPassword('', l10n), l10n.passwordValidation);
    expect(validateLoginPassword('12345', l10n), l10n.passwordMinLength);
    expect(validateLoginPassword('123456', l10n), isNull);
  });
}
