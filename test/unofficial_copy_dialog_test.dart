import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/vpn/domain/original_app_source.dart';
import 'package:defyx_vpn/features/vpn/presentation/unofficial_copy_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/update_dialog_harness.dart';

void main() {
  final opened = <OriginalAppSource>[];
  setUp(opened.clear);
  tearDown(() => TvSupport.debugIsTv = false);

  Future<AppLocalizations> show(
    WidgetTester tester, {
    Locale? locale,
    bool blocked = false,
  }) async {
    final l10n = await pumpUpdateApp(tester, locale: locale);
    UnofficialCopyDialog.show(
      tester.element(find.byType(Scaffold)),
      blocked: blocked,
      onOpen: opened.add,
    );
    await tester.pumpAndSettle();
    return l10n;
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('$locale: says it is a copy and offers the original', (
      tester,
    ) async {
      final l10n = await show(tester, locale: locale);
      expect(find.text(l10n.unofficialCopyTitle), findsOneWidget);
      expect(find.text(l10n.unofficialCopyMessage), findsOneWidget);
      for (final (from, steps) in [
        (l10n.unofficialCopyFromGithub, l10n.unofficialCopyGithubSteps),
        (l10n.unofficialCopyFromPlay, l10n.unofficialCopyPlaySteps),
      ]) {
        expect(find.text('$from $steps'), findsOneWidget);
      }

      // It stays open, since the steps go on after the download.
      await tester.tap(find.text(l10n.unofficialCopyDownload));
      await tester.tap(find.text(l10n.unofficialCopyOpenPlay));
      await tester.pumpAndSettle();
      expect(opened, [OriginalAppSource.github, OriginalAppSource.googlePlay]);
      expect(find.byType(UnofficialCopyDialog), findsOneWidget);

      await tester.tap(find.text(l10n.unofficialCopyLater));
      await tester.pumpAndSettle();
      expect(find.byType(UnofficialCopyDialog), findsNothing);
    });

    testWidgets('$locale: a blocked copy says why it does not connect', (
      tester,
    ) async {
      final l10n = await show(tester, locale: locale, blocked: true);
      expect(find.text(l10n.unofficialCopyBlocked), findsOneWidget);
      expect(find.text(l10n.unofficialCopyMessage), findsNothing);
      expect(find.text(l10n.unofficialCopyDownload), findsOneWidget);
      await tester.tap(find.text(l10n.unofficialCopyDismiss));
      await tester.pumpAndSettle();
      expect(find.byType(UnofficialCopyDialog), findsNothing);
    });
  }

  testWidgets('a TV offers Google Play only, ready for the remote', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    final l10n = await show(tester);
    expect(find.text(l10n.unofficialCopyDownload), findsNothing);
    expect(find.textContaining('GitHub'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opened, [OriginalAppSource.googlePlay]);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(UnofficialCopyDialog), findsNothing);
  });

  testWidgets('it does not spread over the width of a TV or tablet', (
    tester,
  ) async {
    await show(tester);
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 2;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SingleChildScrollView)).width, 420);
  });
}
