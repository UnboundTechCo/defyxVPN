// The link in the introduction dialog copies itself and shows a tick for a
// second. Closing the dialog in the meantime must not crash the app.
import 'dart:async';

import 'package:defyx_vpn/app/shell/navbar/widgets/copyable_link.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, {required bool shown}) =>
    tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: shown ? const CopyableLink(text: 'defyxvpn.com') : null,
          ),
        ),
      ),
    );

/// Taps the link and lets the clipboard's answer, if any, arrive.
Future<void> _tap(WidgetTester tester) async {
  await tester.tap(find.byType(CopyableLink));
  await tester.pump();
  await tester.pump();
}

void main() {
  final copied = <Object?>[];
  setUp(copied.clear);

  /// The clipboard answers once the returned completer completes.
  Completer<void> mockClipboard(WidgetTester tester) {
    final answer = Completer<void>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text']);
        await answer.future;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return answer;
  }

  testWidgets('a tap copies the link and shows a tick for a second', (
    tester,
  ) async {
    mockClipboard(tester).complete();
    await _pump(tester, shown: true);

    await _tap(tester);
    expect(copied, ['defyxvpn.com']);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    // A screen reader says so too.
    final link = tester.getSemantics(find.text('defyxvpn.com'));
    expect(link.value, 'Copied');

    await tester.pump(const Duration(seconds: 1));
    expect(find.byIcon(Icons.content_copy), findsOneWidget);
  });

  testWidgets('a second tap keeps the tick for a full second', (tester) async {
    mockClipboard(tester).complete();
    await _pump(tester, shown: true);

    await _tap(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await _tap(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byIcon(Icons.content_copy), findsOneWidget);
  });

  testWidgets('leaving while the tick shows', (tester) async {
    mockClipboard(tester).complete();
    await _pump(tester, shown: true);
    await _tap(tester);

    await _pump(tester, shown: false);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving before the clipboard answers', (tester) async {
    final clipboard = mockClipboard(tester);
    await _pump(tester, shown: true);
    await _tap(tester);

    await _pump(tester, shown: false);
    clipboard.complete();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
