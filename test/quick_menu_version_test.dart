// The quick menu reads the app's version after it opens. Closing the menu
// before the answer is there must not crash the app.
import 'dart:async';

import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_dialog.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';

const _packageInfo = MethodChannel('dev.fluttercommunity.plus/package_info');

void main() {
  // Real letters: the test font's boxes are too wide for the menu's rows.
  setUpAll(loadAppFonts);

  testWidgets('closing the menu before the version is read', (tester) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final answer = Completer<Map<String, Object>>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_packageInfo, (_) => answer.future);
    addTearDown(() => messenger.setMockMethodCallHandler(_packageInfo, null));

    Future<void> pump({required bool open}) => tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: open ? const QuickMenuDialog() : null),
          ),
        ),
      ),
    );
    await pump(open: true);
    await tester.pump();
    expect(find.byType(QuickMenuDialog), findsOneWidget);

    await pump(open: false);
    answer.complete({
      'appName': 'Defyx',
      'packageName': 'de.unboundtech.defyxvpn',
      'version': '1.0.0',
      'buildNumber': '1',
      'buildSignature': '',
    });
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
