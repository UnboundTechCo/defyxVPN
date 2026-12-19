import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/account_confirm_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppLocalizations l10n;
  bool? result;

  Future<void> open(
    WidgetTester tester,
    Future<bool> Function(BuildContext) show, {
    Locale locale = const Locale('en'),
  }) async {
    result = null;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return Scaffold(
                body: TextButton(
                  onPressed: () async => result = await show(context),
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder button(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(AppButton));

  bool isEnabled(WidgetTester tester, String label) =>
      !tester.widget<AppButton>(button(label)).isDisabled;

  group('sign out', () {
    testWidgets('confirming returns true', (tester) async {
      await open(tester, SignOutDialog.show);
      expect(find.text(l10n.signOutTitle), findsOneWidget);

      await tester.tap(button(l10n.signOut));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('cancel returns false', (tester) async {
      await open(tester, SignOutDialog.show);
      await tester.tap(button(l10n.cancel));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('tapping outside returns false', (tester) async {
      await open(tester, SignOutDialog.show);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });

  group('delete account', () {
    testWidgets('stays disabled until the word is typed', (tester) async {
      await open(tester, DeleteAccountDialog.show);
      expect(find.text(l10n.deleteAccountTitle), findsOneWidget);
      expect(isEnabled(tester, l10n.deleteAccount), isFalse);

      await tester.tap(button(l10n.deleteAccount));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountDialog), findsOneWidget);
      expect(result, isNull);

      await tester.enterText(find.byType(TextFormField), 'DELET');
      await tester.pump();
      expect(isEnabled(tester, l10n.deleteAccount), isFalse);

      await tester.enterText(find.byType(TextFormField), ' delete ');
      await tester.pump();
      expect(isEnabled(tester, l10n.deleteAccount), isTrue);

      await tester.tap(button(l10n.deleteAccount));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('cancel returns false even after typing the word', (
      tester,
    ) async {
      await open(tester, DeleteAccountDialog.show);
      await tester.enterText(find.byType(TextFormField), 'DELETE');
      await tester.pump();
      await tester.tap(button(l10n.cancel));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('Persian asks for the Persian word', (tester) async {
      await open(tester, DeleteAccountDialog.show, locale: const Locale('fa'));
      await tester.enterText(find.byType(TextFormField), 'DELETE');
      await tester.pump();
      expect(isEnabled(tester, l10n.deleteAccount), isFalse);

      await tester.enterText(find.byType(TextFormField), 'حذف');
      await tester.pump();
      expect(isEnabled(tester, l10n.deleteAccount), isTrue);
    });
  });
}
