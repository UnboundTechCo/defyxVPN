// The account page: a guest account named in bold, sign-out asked in a
// toast, and Delete account at the foot.
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/account_confirm_dialogs.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_logged_in.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_page_harness.dart';

void main() {
  late SignedInAuth auth;

  Future<AppLocalizations> open(WidgetTester tester) async {
    auth = await pumpPremiumPage(
      tester,
      Consumer(
        builder: (_, ref, _) =>
            PremiumLoggedIn(ref: ref, email: 'user@example.com'),
      ),
    );
    return AppLocalizations.of(tester.element(find.byType(PremiumLoggedIn)));
  }

  for (final (language, line, bold) in [
    (
      'en',
      'You are currently signed in with a guest account.',
      'guest account',
    ),
    ('fa', 'الان با حساب مهمان وارد شدی.', 'حساب مهمان'),
    (
      'ru',
      'Вы в настоящее время вошли в систему с гостевой учётной записью.',
      'гостевой учётной записью',
    ),
    ('zh', '您当前使用访客账户登录。', '访客账户'),
  ]) {
    testWidgets('a guest account is named in bold, $language', (tester) async {
      await pumpPremiumPage(
        tester,
        Consumer(
          builder: (_, ref, _) =>
              PremiumLoggedIn(ref: ref, email: '', isGuest: true),
        ),
        locale: Locale(language),
      );
      final text = tester.widget<Text>(find.text(line)).textSpan! as TextSpan;
      final heavy = [
        for (final span in text.children!.cast<TextSpan>())
          if (span.style?.fontWeight == FontWeight.w700) span.text,
      ];
      expect(heavy, [bold]);
    });
  }

  testWidgets('Delete account is a grey outline, at the foot of the page', (
    tester,
  ) async {
    final l10n = await open(tester);
    final link = find.text(l10n.deleteAccount.toUpperCase());
    final button = find.ancestor(
      of: link,
      matching: find.byType(OutlinedButton),
    );
    expect(tester.getBottomLeft(button).dy, greaterThan(800));
    final style = tester.widget<OutlinedButton>(button).style!;
    const grey = Color(0xFF7F7F7F);
    expect(style.foregroundColor!.resolve({}), grey);
    expect(style.side!.resolve({})!.color, grey);
  });

  testWidgets('with large text, Sign out moves to its own line', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l10n = await open(tester);
    final ask = find.text(l10n.planningToExit.toUpperCase());
    final signOut = find.text(l10n.signOut.toUpperCase());
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(signOut).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(ask).dy),
    );
  });

  testWidgets('signing out asks in a toast, and says nothing after', (
    tester,
  ) async {
    final l10n = await open(tester);
    final signOut = find.text(l10n.signOut.toUpperCase());

    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.byType(SignOutDialog), findsNothing);
    expect(find.textContaining(l10n.signOutTitle), findsOneWidget);
    await tester.tap(find.text(l10n.cancel.toUpperCase()));
    await tester.pumpAndSettle();
    expect(auth.logouts, 0);

    await tester.tap(signOut);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.confirm.toUpperCase()));
    await tester.pumpAndSettle();
    expect(auth.logouts, 1);
    expect(find.text(l10n.signOutSuccess), findsNothing);
  });

  testWidgets('on TV signing out asks in a dialog', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final l10n = await open(tester);
    await tester.tap(find.text(l10n.signOut.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.byType(SignOutDialog), findsOneWidget);
  });
}
